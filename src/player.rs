use macroquad::prelude::*;

use crate::audio::AudioEngine;
use crate::collision::ScreenCollision;
use crate::input::InputState;
use crate::types::SfxId;

/// Player dimensions in pixels.
const PLAYER_WIDTH: f32 = 16.0;
const PLAYER_HEIGHT: f32 = 21.0;
#[allow(dead_code)]
const DUCK_HEIGHT: f32 = 9.0;

/// Walk speed in pixels per frame.
const WALK_SPEED: i32 = 1;

/// X adjustment applied when turning around (ASM GetJoystick lines 1154/1168).
const TURN_AROUND_X_ADJUST: i32 = 3;

/// Number of animation frames per direction.
const ANIM_FRAMES: u32 = 16;

/// Number of bottom rows to OR together for the feet mask.
/// Original fixfeetmask ORs 4 mask values from the sprite data.
const FEET_MASK_ROWS: usize = 4;

/// Jump trajectory table (vertical displacement per frame).
const JUMP_TABLE: [i32; 12] = [0, -4, -4, -3, -3, -2, -2, -2, -1, -1, -1, -1];

/// Fall/gravity table (vertical displacement per frame).
const FALL_TABLE: [i32; 12] = [0, 1, 1, 1, 1, 2, 2, 2, 3, 3, 4, 4];

/// Terminal fall speed after table is exhausted (Fall >= 12).
const TERMINAL_FALL_SPEED: i32 = 4;

/// Number of rows TestMark checks below feet for ground.
const GROUND_SEARCH_ROWS: i32 = 4;

/// 16-bit feet mask: bit 15 = leftmost pixel, bit 0 = rightmost.
/// Matches original's FeetMaskLeft/FeetMaskRight tables.
#[derive(Debug, Clone, Copy)]
#[must_use]
pub(crate) struct FeetMask(pub(crate) u16);

impl FeetMask {
    /// Compute feet mask for one animation frame by ORing the bottom N rows.
    /// Matches original fixfeetmask (MissionAD40+.asm line 1899).
    pub(crate) fn from_sprite_frame(image: &Image, frame_x: usize, height: usize) -> Self {
        let mut mask: u16 = 0;
        for row_offset in 0..FEET_MASK_ROWS.min(height) {
            let y = height - 1 - row_offset;
            for px in 0..16 {
                let pixel = image.get_pixel((frame_x + px) as u32, y as u32);
                if (pixel.a * 255.0) as u8 > 0 {
                    mask |= 1 << (15 - px);
                }
            }
        }
        Self(mask)
    }

    /// Iterate over the pixel X offsets where this mask has bits set.
    pub(crate) fn pixel_offsets(self) -> impl Iterator<Item = i32> {
        (0..16).filter(move |&bit| self.0 & (1 << (15 - bit)) != 0)
    }
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
#[must_use]
pub(crate) enum Direction {
    Left,
    Right,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
enum VerticalState {
    Grounded,
    Jumping(usize),
    Falling(usize),
}

pub(crate) struct Player {
    pub(crate) x: i32,
    pub(crate) y: i32,
    pub(crate) direction: Direction,
    pub(crate) ducking: bool,
    anim_frame: u32,
    vertical: VerticalState,
}

impl Player {
    pub(crate) fn new(x: i32, y: i32) -> Self {
        Self {
            x,
            y,
            direction: Direction::Right,
            ducking: false,
            anim_frame: 0,
            vertical: VerticalState::Falling(0),
        }
    }

    /// Height of the collision box.
    #[allow(dead_code)]
    pub(crate) fn collision_height(&self) -> i32 {
        if self.ducking {
            DUCK_HEIGHT as i32
        } else {
            PLAYER_HEIGHT as i32
        }
    }

    /// Current animation frame (0-15).
    pub(crate) fn anim_frame(&self) -> u32 {
        self.anim_frame
    }

    /// Force the player into a jump (from Jump enemy type).
    pub(crate) fn start_jump(&mut self) {
        self.vertical = VerticalState::Jumping(1);
    }

    /// Clear falling state (from FollowY/Ride platforms).
    pub(crate) fn clear_fall(&mut self) {
        if matches!(self.vertical, VerticalState::Falling(_)) {
            self.vertical = VerticalState::Grounded;
        }
    }

    /// Feet Y position — the pixel row just below the sprite.
    pub(crate) fn feet_y(&self) -> i32 {
        self.y + PLAYER_HEIGHT as i32
    }

    /// Current feet mask based on direction and animation frame.
    pub(crate) fn current_feet_mask(&self, sprites: &PlayerSprites) -> FeetMask {
        sprites.feet_mask(self.direction, self.anim_frame)
    }

    fn apply_conveyor(&mut self, collision: &ScreenCollision<'_>) {
        const BELT_SPEED: i32 = 2;
        match collision.conveyor_at(self.x, self.feet_y()) {
            Some(Direction::Left) => self.x -= BELT_SPEED,
            Some(Direction::Right) => self.x += BELT_SPEED,
            None => {}
        }
    }

    pub(crate) fn update(
        &mut self,
        input: &InputState,
        collision: &ScreenCollision<'_>,
        sprites: &PlayerSprites,
        audio: &AudioEngine,
    ) {
        // Ducking: only while grounded and holding down
        self.ducking = input.down && self.vertical == VerticalState::Grounded;

        self.apply_conveyor(collision);

        // --- Horizontal movement ---
        // ASM order: GetJoystick sets direction + FeetMask (line 1158/1173),
        // THEN TestWalls checks collision using that mask (line 536-538).
        let mut moved = false;
        if input.left && !self.ducking {
            // Match ASM .left: when turning from right->left, shift X by -3 first.
            if self.direction == Direction::Right {
                self.x -= TURN_AROUND_X_ADJUST;
            }
            self.direction = Direction::Left;
            let feet_mask = sprites.feet_mask(self.direction, self.anim_frame);
            let new_x = self.x - WALK_SPEED;
            if !collision.wall_at_feet(new_x, self.feet_y(), feet_mask) {
                self.x = new_x;
                moved = true;
            }
        } else if input.right && !self.ducking {
            // Match ASM .right: when turning from left->right, shift X by +3 first.
            if self.direction == Direction::Left {
                self.x += TURN_AROUND_X_ADJUST;
            }
            self.direction = Direction::Right;
            let feet_mask = sprites.feet_mask(self.direction, self.anim_frame);
            let new_x = self.x + WALK_SPEED;
            if !collision.wall_at_feet(new_x, self.feet_y(), feet_mask) {
                self.x = new_x;
                moved = true;
            }
        }

        if moved && self.vertical == VerticalState::Grounded {
            self.anim_frame = (self.anim_frame + 1) % ANIM_FRAMES;
            // Foot-down step sound — fires twice per 16-frame walk cycle
            // (left foot / right foot), matching ASM GetJoystick lines 1222 & 1226.
            if self.anim_frame.is_multiple_of(8) {
                audio.play_sfx(SfxId::Step);
            }
        }

        // Jump initiation
        if input.jump && self.vertical == VerticalState::Grounded && !self.ducking {
            self.vertical = VerticalState::Jumping(0);
            audio.play_sfx(SfxId::Jump);
        }

        // --- Vertical movement ---
        // Feet mask for ground checks (use updated direction/frame after movement)
        let feet_mask = sprites.feet_mask(self.direction, self.anim_frame);

        match self.vertical {
            VerticalState::Grounded => {
                match collision.find_mark_row(self.x, self.feet_y(), feet_mask, GROUND_SEARCH_ROWS)
                {
                    Some(0) => {}
                    Some(dy) => {
                        self.y += dy;
                    }
                    None => {
                        self.vertical = VerticalState::Falling(1);
                    }
                }
            }
            VerticalState::Jumping(step) => {
                // No collision check during jump (original TestJumpFall).
                if step < JUMP_TABLE.len() {
                    self.y += JUMP_TABLE[step];
                    self.vertical = VerticalState::Jumping(step + 1);
                } else {
                    self.vertical = VerticalState::Falling(0);
                }
            }
            VerticalState::Falling(step) => {
                let dy = if step < FALL_TABLE.len() {
                    FALL_TABLE[step]
                } else {
                    TERMINAL_FALL_SPEED
                };

                self.y += dy;

                match collision.find_mark_row(self.x, self.feet_y(), feet_mask, GROUND_SEARCH_ROWS)
                {
                    Some(0) => {
                        self.vertical = VerticalState::Grounded;
                    }
                    Some(offset) => {
                        self.y += offset;
                        self.vertical = VerticalState::Grounded;
                    }
                    None => {
                        if step < FALL_TABLE.len() {
                            self.vertical = VerticalState::Falling(step + 1);
                        }
                    }
                }
            }
        }
    }
}

/// Loaded player sprite assets with precomputed feet masks.
pub(crate) struct PlayerSprites {
    walk_left: Texture2D,
    walk_right: Texture2D,
    fire_left: Texture2D,
    fire_right: Texture2D,
    duck_left: Texture2D,
    duck_right: Texture2D,
    /// CPU-side image data for pixel-perfect collision.
    walk_right_img: Image,
    walk_left_img: Image,
    fire_right_img: Image,
    fire_left_img: Image,
    duck_right_img: Image,
    duck_left_img: Image,
    /// Per-frame feet masks, matching original FeetMaskRight (16 entries).
    feet_right: [FeetMask; 16],
    /// Per-frame feet masks, matching original FeetMaskLeft (16 entries).
    feet_left: [FeetMask; 16],
}

impl PlayerSprites {
    pub(crate) fn load() -> Result<Self, String> {
        // Load images for feet mask computation
        let walk_right_img = crate::assets::load_image("sprites/player_walk_right.png")?;
        let walk_left_img = crate::assets::load_image("sprites/player_walk_left.png")?;

        // Compute per-frame feet masks (matching original fixfeetmask)
        let height = walk_right_img.height();
        let mut feet_right = [FeetMask(0); 16];
        let mut feet_left = [FeetMask(0); 16];
        for frame in 0..16 {
            feet_right[frame] = FeetMask::from_sprite_frame(&walk_right_img, frame * 16, height);
            feet_left[frame] = FeetMask::from_sprite_frame(&walk_left_img, frame * 16, height);
        }

        // Create textures from images
        let walk_right = Texture2D::from_image(&walk_right_img);
        walk_right.set_filter(FilterMode::Nearest);
        let walk_left = Texture2D::from_image(&walk_left_img);
        walk_left.set_filter(FilterMode::Nearest);

        let fire_left_img = crate::assets::load_image("sprites/player_fire_left.png")?;
        let fire_right_img = crate::assets::load_image("sprites/player_fire_right.png")?;
        let fire_left = Texture2D::from_image(&fire_left_img);
        fire_left.set_filter(FilterMode::Nearest);
        let fire_right = Texture2D::from_image(&fire_right_img);
        fire_right.set_filter(FilterMode::Nearest);

        let duck_left_img = crate::assets::load_image("sprites/duck_left.png")?;
        let duck_right_img = crate::assets::load_image("sprites/duck_right.png")?;
        let duck_left = Texture2D::from_image(&duck_left_img);
        duck_left.set_filter(FilterMode::Nearest);
        let duck_right = Texture2D::from_image(&duck_right_img);
        duck_right.set_filter(FilterMode::Nearest);

        Ok(Self {
            walk_left,
            walk_right,
            fire_left,
            fire_right,
            duck_left,
            duck_right,
            walk_right_img,
            walk_left_img,
            fire_right_img,
            fire_left_img,
            duck_right_img,
            duck_left_img,
            feet_right,
            feet_left,
        })
    }

    /// Get CPU-side walk image data for pixel-perfect collision.
    pub(crate) fn walk_images(&self) -> (&Image, &Image) {
        (&self.walk_right_img, &self.walk_left_img)
    }

    /// Get CPU-side fire image data for pixel-perfect collision.
    pub(crate) fn fire_images(&self) -> (&Image, &Image) {
        (&self.fire_right_img, &self.fire_left_img)
    }

    /// Get CPU-side duck image data for pixel-perfect collision.
    pub(crate) fn duck_images(&self) -> (&Image, &Image) {
        (&self.duck_right_img, &self.duck_left_img)
    }

    /// Get the feet mask for the current direction and animation frame.
    pub(crate) fn feet_mask(&self, direction: Direction, frame: u32) -> FeetMask {
        let idx = frame as usize % 16;
        match direction {
            Direction::Right => self.feet_right[idx],
            Direction::Left => self.feet_left[idx],
        }
    }

    pub(crate) fn draw(&self, player: &Player, firing_pose: bool) {
        let px = player.x as f32;
        let py = player.y as f32;

        if player.ducking {
            let tex = match player.direction {
                Direction::Left => &self.duck_left,
                Direction::Right => &self.duck_right,
            };
            draw_texture_ex(tex, px, py, WHITE, DrawTextureParams::default());
        } else {
            let tex = match (player.direction, firing_pose) {
                (Direction::Left, true) => &self.fire_left,
                (Direction::Right, true) => &self.fire_right,
                (Direction::Left, false) => &self.walk_left,
                (Direction::Right, false) => &self.walk_right,
            };
            let frame_x = player.anim_frame as f32 * PLAYER_WIDTH;
            draw_texture_ex(
                tex,
                px,
                py,
                WHITE,
                DrawTextureParams {
                    source: Some(Rect::new(frame_x, 0.0, PLAYER_WIDTH, PLAYER_HEIGHT)),
                    ..Default::default()
                },
            );
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::collision::TileCollisionData;
    use crate::level::load_map;

    #[test]
    fn upper_belt_in_level_two_screen_six_carries_left_for_a_full_second() {
        let map = load_map("levels/level2/maps/screen6.ron").unwrap();
        let image = crate::assets::load_image("level1/background1.png").unwrap();
        let tiles = TileCollisionData::from_tileset(&image);
        let collision = ScreenCollision::new(&map, &tiles);
        let mut player = Player::new(224, 40 - PLAYER_HEIGHT as i32);
        for _ in 0..50 {
            assert!(collision.is_mark_at(player.x + 8, player.feet_y()));
            player.apply_conveyor(&collision);
        }
        assert_eq!((player.x, player.feet_y()), (124, 40));
    }

    #[test]
    fn conveyors_carry_the_player_on_the_foot_row() {
        let image = crate::assets::load_image("level1/background1.png").unwrap();
        let tiles = TileCollisionData::from_tileset(&image);
        for (path, x, feet_y, shift) in [
            ("levels/level1/maps/screen5.ron", 184, 120, 2),
            ("levels/level1/maps/screen5.ron", 160, 120, 2), // Third sampled tile touches the belt.
            ("levels/level1/maps/screen5.ron", 184, 119, 0),
            ("levels/level1/maps/screen5.ron", 208, 120, 0),
            ("levels/level2/maps/screen1.ron", 64, 40, -2),
        ] {
            let map = load_map(path).unwrap();
            let collision = ScreenCollision::new(&map, &tiles);
            let mut player = Player::new(x, feet_y - PLAYER_HEIGHT as i32);
            player.apply_conveyor(&collision);
            assert_eq!((player.x, player.feet_y()), (x + shift, feet_y));
        }
    }
}
