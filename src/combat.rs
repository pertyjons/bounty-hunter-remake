use crate::audio::AudioEngine;
use crate::enemy::{Enemy, EnemyType};
use crate::player::Player;
use crate::sprites::SpriteCache;
use crate::types::{Lives, Score, SfxId};

/// Player width for collision (fixed 16 pixels, hardware sprite width).
const PLAYER_WIDTH: i32 = 16;

/// Full player height.
const PLAYER_HEIGHT: i32 = 21;

/// When ducking: Y offset added to player position for collision.
const DUCK_Y_OFFSET: i32 = 11;

/// When ducking: height reduction subtracted from collision height.
const DUCK_HEIGHT_REDUCTION: i32 = 9;

/// Invulnerability duration in frames after taking damage.
const INVULNERABLE_FRAMES: u16 = 120;

/// Result of processing player-enemy collisions for one frame.
#[derive(Default)]
pub(crate) struct CollisionResult {
    pub(crate) points_gained: i32,
    pub(crate) lives_delta: i32,
    pub(crate) game_over: bool,
    pub(crate) trigger_exit: bool,
    pub(crate) force_jump: bool,
    pub(crate) player_dx: i32,
    pub(crate) ride_y: Option<i32>,
    pub(crate) player_dy: i32,
    pub(crate) clear_fall: bool,
    /// Player death: spawn a large explosion at this position. Matches ASM
    /// lines 788-791 (`exp_XPos`/`exp_YPos` + `Explosion = 15`).
    pub(crate) player_explosion: Option<(i32, i32)>,
}

/// Get the player's collision bounds (with duck compensation).
fn player_bounds(player: &Player) -> (i32, i32, i32, i32) {
    let (py, ph) = if player.ducking {
        (
            player.y + DUCK_Y_OFFSET,
            PLAYER_HEIGHT - DUCK_HEIGHT_REDUCTION,
        )
    } else {
        (player.y, PLAYER_HEIGHT)
    };
    (player.x, py, PLAYER_WIDTH, ph)
}

/// Get an enemy's collision bounds (width excludes Amiga blitword).
fn enemy_bounds(enemy: &Enemy) -> (i32, i32, i32, i32) {
    let ew = (enemy.def.width_words as i32 - 1).max(1) * 16;
    (enemy.x, enemy.y, ew, enemy.def.height as i32)
}

/// Fast AABB overlap test between two rectangles.
#[allow(clippy::too_many_arguments)]
fn aabb_overlap(ax: i32, ay: i32, aw: i32, ah: i32, bx: i32, by: i32, bw: i32, bh: i32) -> bool {
    ax < bx + bw && ax + aw > bx && ay < by + bh && ay + ah > by
}

/// Pixel-perfect collision between player and enemy sprites.
///
/// Emulates Amiga hardware sprite collision (CLXDAT register):
/// 1. Fast AABB reject
/// 2. For overlapping region, check if any non-transparent pixels overlap
///
/// Player sprite: horizontal sheet (16px per frame, indexed by anim_frame).
/// Enemy sprite: vertical sheet (full width, indexed by render_frame * height).
fn pixel_perfect_overlap(
    player: &Player,
    walk_images: (&macroquad::prelude::Image, &macroquad::prelude::Image),
    fire_images: (&macroquad::prelude::Image, &macroquad::prelude::Image),
    duck_images: (&macroquad::prelude::Image, &macroquad::prelude::Image),
    firing_pose: bool,
    enemy: &Enemy,
    enemy_image: &macroquad::prelude::Image,
) -> bool {
    let (px, py, pw, ph) = player_bounds(player);
    let (ex, ey, _ew_aabb, eh) = enemy_bounds(enemy);

    // Use actual image width for enemy (not AABB width)
    let enemy_img_w = enemy_image.width() as i32;
    let ew = enemy_img_w;

    // AABB check first
    if !aabb_overlap(px, py, pw, ph, ex, ey, ew, eh) {
        return false;
    }

    // Compute overlap rectangle
    let ox_start = px.max(ex);
    let oy_start = py.max(ey);
    let ox_end = (px + pw).min(ex + ew);
    let oy_end = (py + ph).min(ey + eh);

    // Pick correct player image based on direction AND duck state
    let (player_img, player_frame_x, player_sprite_y) = if player.ducking {
        // Duck: single frame (no animation sheet), drawn at player.y
        let img = match player.direction {
            crate::player::Direction::Right => duck_images.0,
            crate::player::Direction::Left => duck_images.1,
        };
        (img, 0, player.y)
    } else if firing_pose {
        // Fire: horizontal sheet, each frame 16px wide
        let img = match player.direction {
            crate::player::Direction::Right => fire_images.0,
            crate::player::Direction::Left => fire_images.1,
        };
        (img, player.anim_frame() as i32 * 16, player.y)
    } else {
        // Walk: horizontal sheet, each frame 16px wide
        let img = match player.direction {
            crate::player::Direction::Right => walk_images.0,
            crate::player::Direction::Left => walk_images.1,
        };
        (img, player.anim_frame() as i32 * 16, player.y)
    };

    // Enemy frame: vertical sheet, each frame is height pixels tall
    let enemy_frame_y = enemy.render_frame() as i32 * enemy.def.height as i32;

    // Check each pixel in the overlap region
    for sy in oy_start..oy_end {
        for sx in ox_start..ox_end {
            // Player pixel: position in sprite sheet
            let pp_x = (sx - player.x + player_frame_x) as u32;
            let pp_y = (sy - player_sprite_y) as u32;
            if pp_x >= player_img.width() as u32 || pp_y >= player_img.height() as u32 {
                continue;
            }
            let p_pixel = player_img.get_pixel(pp_x, pp_y);
            if (p_pixel.a * 255.0) as u8 == 0 {
                continue;
            }

            // Enemy pixel: position in sprite sheet
            let ep_x = (sx - ex) as u32;
            let ep_y = (sy - ey + enemy_frame_y) as u32;
            if ep_x >= enemy_image.width() as u32 || ep_y >= enemy_image.height() as u32 {
                continue;
            }
            let e_pixel = enemy_image.get_pixel(ep_x, ep_y);
            if (e_pixel.a * 255.0) as u8 == 0 {
                continue;
            }

            // Both pixels are opaque — collision!
            return true;
        }
    }

    false
}

/// Process all player-enemy collisions for one frame.
/// Uses pixel-perfect collision matching Amiga hardware CLXDAT behavior.
#[allow(clippy::too_many_arguments)]
pub(crate) fn check_collisions(
    player: &Player,
    enemies: &mut [Enemy],
    can_take_damage: bool,
    lives: Lives,
    sprite_cache: &SpriteCache,
    walk_images: (&macroquad::prelude::Image, &macroquad::prelude::Image),
    fire_images: (&macroquad::prelude::Image, &macroquad::prelude::Image),
    duck_images: (&macroquad::prelude::Image, &macroquad::prelude::Image),
    firing_pose: bool,
    audio: &AudioEngine,
) -> CollisionResult {
    let mut result = CollisionResult::default();

    for enemy in enemies.iter_mut() {
        if enemy.dead {
            continue;
        }

        // Get enemy sprite image for pixel test
        let enemy_image = match sprite_cache.get_image(&enemy.def.sprite) {
            Some(img) => img,
            None => continue,
        };

        if !pixel_perfect_overlap(
            player,
            walk_images,
            fire_images,
            duck_images,
            firing_pose,
            enemy,
            enemy_image,
        ) {
            continue;
        }

        // ASM processes only the FIRST collision and returns (line 746-751).
        match enemy.def.enemy_type {
            EnemyType::Enemy | EnemyType::Hurt => {
                if can_take_damage {
                    result.lives_delta = -1;
                    // Explosion + sound fire on every life loss (ASM 787-791),
                    // not just the last one.
                    result.player_explosion = Some((player.x, player.y));
                    audio.play_sfx(SfxId::BountyDie);
                    if lives.0 <= 1 {
                        result.game_over = true;
                    }
                }
            }

            EnemyType::Coin => {
                result.points_gained += enemy.def.type_data as i32;
                enemy.dead = true;
                // ASM line 857.
                audio.play_sfx(SfxId::GetCoin);
            }

            EnemyType::Health => {
                result.lives_delta += enemy.def.type_data as i32;
                enemy.dead = true;
                // ASM line 862.
                audio.play_sfx(SfxId::GetHealth);
            }

            EnemyType::Shield | EnemyType::Firepower => {
                enemy.dead = true;
            }

            EnemyType::FollowX => {
                result.player_dx += enemy.def.type_data as i32;
            }

            EnemyType::FollowY => {
                result.player_dy += enemy.def.type_data as i32;
                result.clear_fall = true;
            }

            EnemyType::Ride => {
                let player_feet = player.y + PLAYER_HEIGHT;
                if player_feet <= enemy.y + enemy.def.height as i32 {
                    result.ride_y = Some(enemy.y - PLAYER_HEIGHT + 1);
                    result.clear_fall = true;
                }
            }

            EnemyType::RideAndFollow => {
                let player_feet = player.y + PLAYER_HEIGHT;
                if player_feet <= enemy.y + enemy.def.height as i32 {
                    result.ride_y = Some(enemy.y - PLAYER_HEIGHT + 1);
                    result.player_dx += enemy.def.type_data as i32;
                    result.clear_fall = true;
                }
            }

            EnemyType::Exit => {
                result.trigger_exit = true;
            }

            EnemyType::Jump => {
                result.force_jump = true;
            }

            EnemyType::Dummy
            | EnemyType::ThiefMoney
            | EnemyType::ThiefPoints
            | EnemyType::ThiefWeapon => {}
        }
        break; // First match only, matching ASM behavior
    }

    result
}

/// Game state passed to collision result application.
pub(crate) struct GameState<'a> {
    pub(crate) player: &'a mut Player,
    pub(crate) score: &'a mut Score,
    pub(crate) lives: &'a mut Lives,
    pub(crate) invulnerable: u16,
    pub(crate) start_x: i32,
    pub(crate) start_y: i32,
}

/// Apply collision results to game state.
/// Returns the new invulnerability timer value.
pub(crate) fn apply_collision_result(result: &CollisionResult, state: &mut GameState<'_>) -> u16 {
    let mut new_invuln = state.invulnerable;

    if result.points_gained > 0 {
        state.score.0 = state.score.0.saturating_add(result.points_gained as u32);
    }

    if result.lives_delta < 0 && state.invulnerable == 0 {
        state.lives.0 = state.lives.0.saturating_sub((-result.lives_delta) as u16);
        new_invuln = INVULNERABLE_FRAMES;
        state.player.x = state.start_x;
        state.player.y = state.start_y;
    } else if result.lives_delta > 0 {
        state.lives.0 = state
            .lives
            .0
            .saturating_add(result.lives_delta as u16)
            .min(6);
    }

    state.player.x += result.player_dx;
    state.player.y += result.player_dy;

    if let Some(ride_y) = result.ride_y {
        state.player.y = ride_y;
    }

    if result.force_jump {
        state.player.start_jump();
    }

    new_invuln
}
