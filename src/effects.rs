use macroquad::prelude::*;

use crate::audio::AudioEngine;
use crate::collision::ScreenCollision;
use crate::enemy::{Enemy, EnemyType};
use crate::player::{Direction, Player};
use crate::sprites::SpriteCache;
use crate::types::{FirePower, MAX_FIREPOWER, Score, SfxId};

/// Fire projectile speed in pixels per frame (from ASM weapon movetable).
const FIRE_SPEED: i32 = 4;

/// Number of movement steps for the short-range weapon.
const FIRE_STEPS_SHORT: u16 = 8;

/// Firepower cost per shot.
const FIRE_COST: u16 = 2;

/// Firepower regeneration per frame (when not firing).
const FIRE_REGEN: u16 = 1;

/// Fire projectile X offset from player position.
const FIRE_REL_X: i32 = 4;

/// Fire projectile Y offset from player position.
const FIRE_REL_Y: i32 = 7;

/// Additional Y offset when player is ducking.
const FIRE_DUCK_Y: i32 = 9;

/// Fire animation: 3 frames, speed 2.
const FIRE_ANIM_FRAMES: u16 = 3;
const FIRE_ANIM_SPEED: u16 = 2;
const FIRE_FRAME_W: u32 = 16;
const FIRE_FRAME_H: u32 = 2;

/// Large explosion frames (enemy/player death).
const LARGE_EXPLOSION_FRAMES: u16 = 15;

/// Wall explosion frames (fire hits wall/enemy).
const WALL_EXPLOSION_FRAMES: u16 = 9;

/// Active fire projectile.
pub(crate) struct FireProjectile {
    pub(crate) x: i32,
    pub(crate) y: i32,
    pub(crate) direction: Direction,
    /// Steps remaining before projectile expires.
    steps_remaining: u16,
    /// Animation frame (0-2).
    anim_frame: u16,
    /// Animation speed counter.
    anim_counter: u16,
    /// Whether the projectile is active.
    pub(crate) active: bool,
}

impl FireProjectile {
    pub(crate) fn new() -> Self {
        Self {
            x: 0,
            y: 0,
            direction: Direction::Right,
            steps_remaining: 0,
            anim_frame: 0,
            anim_counter: 0,
            active: false,
        }
    }

    /// Initiate a new shot from the player's position.
    pub(crate) fn shoot(&mut self, player: &Player) {
        self.x = player.x + FIRE_REL_X;
        self.y = player.y + FIRE_REL_Y;
        if player.ducking {
            self.y += FIRE_DUCK_Y;
        }
        self.direction = player.direction;
        self.steps_remaining = FIRE_STEPS_SHORT;
        self.anim_frame = 0;
        self.anim_counter = 0;
        self.active = true;
    }

    /// Update projectile position and animation. Returns false if expired.
    pub(crate) fn update(&mut self) {
        if !self.active {
            return;
        }

        // Move projectile
        match self.direction {
            Direction::Right => self.x += FIRE_SPEED,
            Direction::Left => self.x -= FIRE_SPEED,
        }

        self.steps_remaining -= 1;
        if self.steps_remaining == 0 {
            self.active = false;
            return;
        }

        // Animate (3 frames, speed 2)
        self.anim_counter += 1;
        if self.anim_counter > FIRE_ANIM_SPEED {
            self.anim_counter = 0;
            self.anim_frame = (self.anim_frame + 1) % FIRE_ANIM_FRAMES;
        }
    }

    /// Check if the projectile hits a wall at its current position.
    ///
    /// Uses the projectile sprite's opaque pixels (per frame/direction),
    /// matching Amiga hardware CLXDAT sprite-vs-playfield behavior.
    pub(crate) fn hits_wall(&self, collision: &ScreenCollision<'_>, sprites: &FireSprites) -> bool {
        if !self.active {
            return false;
        }
        let frame = self.anim_frame as usize % FIRE_ANIM_FRAMES as usize;
        for (dx, dy) in sprites.opaque_pixels(self.direction, frame) {
            if collision.is_wall_at(self.x + dx, self.y + dy) {
                return true;
            }
        }
        false
    }

    /// Check if the projectile hits an enemy. Returns the index if hit.
    ///
    /// Uses pixel-perfect overlap against the enemy's rendered animation frame.
    pub(crate) fn hits_enemy(
        &self,
        enemies: &[Enemy],
        sprites: &FireSprites,
        sprite_cache: &SpriteCache,
    ) -> Option<usize> {
        if !self.active {
            return None;
        }
        let frame = self.anim_frame as usize % FIRE_ANIM_FRAMES as usize;
        let fire_pixels = sprites.opaque_pixels(self.direction, frame);
        if fire_pixels.is_empty() {
            return None;
        }

        for (i, enemy) in enemies.iter().enumerate() {
            // Only enemy_Type_Enemy can be hit by fire (ASM line 621)
            if enemy.dead || enemy.def.enemy_type != EnemyType::Enemy {
                continue;
            }
            let Some(enemy_image) = sprite_cache.get_image(&enemy.def.sprite) else {
                continue;
            };

            if fire_hits_enemy_pixels(self.x, self.y, fire_pixels, enemy, enemy_image) {
                return Some(i);
            }
        }
        None
    }

    /// Deactivate the projectile.
    pub(crate) fn deactivate(&mut self) {
        self.active = false;
    }
}

/// Explosion state (large or wall-sized).
pub(crate) struct Explosion {
    pub(crate) x: i32,
    pub(crate) y: i32,
    pub(crate) frames_remaining: u16,
    pub(crate) total_frames: u16,
    pub(crate) is_wall: bool,
}

impl Explosion {
    pub(crate) fn large(x: i32, y: i32) -> Self {
        Self {
            x,
            y,
            frames_remaining: LARGE_EXPLOSION_FRAMES,
            total_frames: LARGE_EXPLOSION_FRAMES,
            is_wall: false,
        }
    }

    pub(crate) fn wall(x: i32, y: i32) -> Self {
        Self {
            x,
            y,
            frames_remaining: WALL_EXPLOSION_FRAMES,
            total_frames: WALL_EXPLOSION_FRAMES,
            is_wall: true,
        }
    }

    pub(crate) fn update(&mut self) {
        if self.frames_remaining > 0 {
            self.frames_remaining -= 1;
            // Wall explosions drift downward 1px per frame
            if self.is_wall {
                self.y += 1;
            }
        }
    }

    pub(crate) fn is_active(&self) -> bool {
        self.frames_remaining > 0
    }

    /// Current animation frame index (0 = newest, total-1 = oldest).
    pub(crate) fn current_frame(&self) -> u16 {
        self.total_frames - self.frames_remaining
    }
}

/// Handle fire button, firepower, and projectile creation.
pub(crate) fn update_fire(
    fire_pressed: bool,
    player: &Player,
    projectile: &mut FireProjectile,
    firepower: &mut FirePower,
    audio: &AudioEngine,
) {
    if fire_pressed && !projectile.active && firepower.0 >= FIRE_COST {
        // Fire new projectile
        firepower.0 -= FIRE_COST;
        projectile.shoot(player);
        // Player's shot sound (ASM line 917 — label "EnemyShoot" is misleading).
        audio.play_sfx(SfxId::EnemyShoot);
    } else if !fire_pressed && firepower.0 < MAX_FIREPOWER {
        // Regenerate firepower when not firing
        firepower.0 = (firepower.0 + FIRE_REGEN).min(MAX_FIREPOWER);
    }
}

/// Process fire vs enemy/wall collisions. Returns explosions to create.
#[allow(clippy::too_many_arguments)]
pub(crate) fn process_fire_collisions(
    projectile: &mut FireProjectile,
    enemies: &mut [Enemy],
    collision: &ScreenCollision<'_>,
    score: &mut Score,
    sprites: &FireSprites,
    sprite_cache: &SpriteCache,
    audio: &AudioEngine,
) -> Vec<Explosion> {
    let mut explosions = Vec::new();

    if !projectile.active {
        return explosions;
    }

    // ASM order: wall first (TestFireWall, line 593), then enemy (TestFireEnemies, line 606).
    // This prevents shots from hitting enemies through walls.

    // 1. Check fire vs wall
    if projectile.hits_wall(collision, sprites) {
        explosions.push(Explosion::wall(projectile.x, projectile.y));
        audio.play_sfx(SfxId::WallShoot);
        projectile.deactivate();
        return explosions;
    }

    // 2. Check fire vs enemies (only enemy_Type_Enemy)
    if let Some(idx) = projectile.hits_enemy(enemies, sprites, sprite_cache) {
        let enemy = &mut enemies[idx];
        enemy.def.hits -= 1;

        explosions.push(Explosion::wall(projectile.x, projectile.y));
        // ASM lines 691-692: wallshoot also plays on enemy hit.
        audio.play_sfx(SfxId::WallShoot);

        if enemy.def.hits == 0 {
            enemy.dead = true;
            score.0 += enemy.def.type_data.max(0) as u32;
            explosions.push(Explosion::large(enemy.x, enemy.y));
            // ASM line 668: enemy death sound.
            audio.play_sfx(SfxId::DieEnemy);
        }

        projectile.deactivate();
    }

    explosions
}

fn fire_hits_enemy_pixels(
    fire_x: i32,
    fire_y: i32,
    fire_pixels: &[(i32, i32)],
    enemy: &Enemy,
    enemy_image: &Image,
) -> bool {
    let (mut min_fx, mut max_fx) = (i32::MAX, i32::MIN);
    let (mut min_fy, mut max_fy) = (i32::MAX, i32::MIN);
    for (dx, dy) in fire_pixels {
        min_fx = min_fx.min(*dx);
        max_fx = max_fx.max(*dx);
        min_fy = min_fy.min(*dy);
        max_fy = max_fy.max(*dy);
    }

    let fire_left = fire_x + min_fx;
    let fire_right = fire_x + max_fx + 1;
    let fire_top = fire_y + min_fy;
    let fire_bottom = fire_y + max_fy + 1;

    let enemy_left = enemy.x;
    let enemy_top = enemy.y;
    let enemy_w = enemy_image.width() as i32;
    let enemy_h = enemy.def.height as i32;
    let enemy_right = enemy_left + enemy_w;
    let enemy_bottom = enemy_top + enemy_h;

    if fire_left >= enemy_right
        || fire_right <= enemy_left
        || fire_top >= enemy_bottom
        || fire_bottom <= enemy_top
    {
        return false;
    }

    let frame_y = enemy.render_frame() as i32 * enemy_h;
    for (dx, dy) in fire_pixels {
        let sx = fire_x + *dx;
        let sy = fire_y + *dy;
        if sx < enemy_left || sx >= enemy_right || sy < enemy_top || sy >= enemy_bottom {
            continue;
        }

        let ex = (sx - enemy_left) as u32;
        let ey = (sy - enemy_top + frame_y) as u32;
        if ex >= enemy_image.width() as u32 || ey >= enemy_image.height() as u32 {
            continue;
        }
        if enemy_image.get_pixel(ex, ey).a > 0.0 {
            return true;
        }
    }

    false
}

/// Fire sprite textures (left and right).
pub(crate) struct FireSprites {
    right: Texture2D,
    left: Texture2D,
    right_opaque: Vec<Vec<(i32, i32)>>,
    left_opaque: Vec<Vec<(i32, i32)>>,
}

impl FireSprites {
    pub(crate) fn load() -> Result<Self, String> {
        let right_img = crate::assets::load_image("sprites/fire_right.png")?;
        let right = Texture2D::from_image(&right_img);
        right.set_filter(FilterMode::Nearest);
        let left_img = crate::assets::load_image("sprites/fire_left.png")?;
        let left = Texture2D::from_image(&left_img);
        left.set_filter(FilterMode::Nearest);

        Ok(Self {
            right,
            left,
            right_opaque: extract_opaque_pixels(
                &right_img,
                FIRE_FRAME_W,
                FIRE_FRAME_H,
                FIRE_ANIM_FRAMES as usize,
            ),
            left_opaque: extract_opaque_pixels(
                &left_img,
                FIRE_FRAME_W,
                FIRE_FRAME_H,
                FIRE_ANIM_FRAMES as usize,
            ),
        })
    }

    fn opaque_pixels(&self, direction: Direction, frame: usize) -> &[(i32, i32)] {
        match direction {
            Direction::Right => self.right_opaque.get(frame).map_or(&[], Vec::as_slice),
            Direction::Left => self.left_opaque.get(frame).map_or(&[], Vec::as_slice),
        }
    }
}

fn extract_opaque_pixels(
    image: &Image,
    frame_w: u32,
    frame_h: u32,
    frames: usize,
) -> Vec<Vec<(i32, i32)>> {
    let mut per_frame = Vec::with_capacity(frames);
    let img_h = image.height() as u32;

    for frame in 0..frames {
        let src_y = frame as u32 * frame_h;
        if src_y >= img_h {
            per_frame.push(Vec::new());
            continue;
        }

        let mut pixels = Vec::new();
        for y in 0..frame_h {
            for x in 0..frame_w {
                let p = image.get_pixel(x, src_y + y);
                if p.a > 0.0 {
                    pixels.push((x as i32, y as i32));
                }
            }
        }
        per_frame.push(pixels);
    }

    per_frame
}

/// Draw the fire projectile using the animated sprite.
/// Sprite sheet: 16×6 (3 frames of 16×2, stacked vertically).
pub(crate) fn draw_fire(projectile: &FireProjectile, sprites: &FireSprites) {
    if !projectile.active {
        return;
    }
    let tex = match projectile.direction {
        Direction::Right => &sprites.right,
        Direction::Left => &sprites.left,
    };
    let frame_h = 2.0;
    let src_y = projectile.anim_frame as f32 * frame_h;
    draw_texture_ex(
        tex,
        projectile.x as f32,
        projectile.y as f32,
        WHITE,
        DrawTextureParams {
            source: Some(Rect::new(0.0, src_y, 16.0, frame_h)),
            ..Default::default()
        },
    );
}

/// Draw active explosions using the explosion sprite sheets.
pub(crate) fn draw_explosions(
    explosions: &[Explosion],
    explosion_tex: Option<&Texture2D>,
    wall_explosion_tex: Option<&Texture2D>,
) {
    for exp in explosions {
        if !exp.is_active() {
            continue;
        }
        let frame = exp.current_frame();

        if exp.is_wall {
            if let Some(tex) = wall_explosion_tex {
                // wall_explosion.png: 144×10, 9 frames of 16×10 (horizontal sheet)
                let frame_w = 16.0;
                let frame_h = 10.0;
                draw_texture_ex(
                    tex,
                    exp.x as f32,
                    exp.y as f32,
                    WHITE,
                    DrawTextureParams {
                        source: Some(Rect::new(frame as f32 * frame_w, 0.0, frame_w, frame_h)),
                        ..Default::default()
                    },
                );
            } else {
                // Placeholder
                draw_rectangle(
                    exp.x as f32,
                    exp.y as f32,
                    10.0,
                    10.0,
                    Color::new(1.0, 0.5, 0.0, 0.8),
                );
            }
        } else if let Some(tex) = explosion_tex {
            // explosion.png: 480×38, 15 frames of 32×38 (horizontal sheet)
            let frame_w = 32.0;
            let frame_h = 38.0;
            draw_texture_ex(
                tex,
                exp.x as f32,
                exp.y as f32,
                WHITE,
                DrawTextureParams {
                    source: Some(Rect::new(frame as f32 * frame_w, 0.0, frame_w, frame_h)),
                    ..Default::default()
                },
            );
        } else {
            draw_rectangle(
                exp.x as f32,
                exp.y as f32,
                32.0,
                38.0,
                Color::new(1.0, 0.0, 0.0, 0.8),
            );
        }
    }
}
