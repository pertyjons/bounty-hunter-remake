use macroquad::prelude::*;

use crate::collision::{ScreenCollision, TileCollisionData};
use crate::effects::FireProjectile;
use crate::enemy::{Enemy, EnemyType};
use crate::level::Level;
use crate::player::{Direction, FeetMask, Player, PlayerSprites};
use crate::types::{GAME_HEIGHT, GAME_WIDTH, ScreenIndex, TILE_SIZE};

/// Place the player at the nearest usable entrance when stepping through maps in file order.
pub(crate) fn screen_entry(
    level: &Level,
    current: ScreenIndex,
    player: &Player,
    direction: Direction,
    tiles: &TileCollisionData,
    feet_mask: FeetMask,
) -> Option<(ScreenIndex, Player)> {
    let index = match direction {
        Direction::Left => current.0.checked_sub(1)?,
        Direction::Right => current.0 + 1,
    };
    let room = level.screens.get(index)?;
    let next = ScreenIndex(index);
    // The isolated bonus room is reached from below on a rope.
    if level.neighbor(next, -1, 0).is_none()
        && level.neighbor(next, 1, 0).is_none()
        && level.neighbor(next, 0, 1).is_some()
        && let Some(rope) = room.enemies.iter().find(|e| {
            e.def.enemy_type == EnemyType::FollowY
                && e.y + i32::from(e.def.height) == GAME_HEIGHT as i32
        })
    {
        return Some((next, Player::new(rope.x, crate::TRANSITION_DOWN_Y - 1)));
    }

    let collision = ScreenCollision::new(&room.map, tiles);
    let width = PLAYER_WIDTH;
    let height = PLAYER_HEIGHT;
    let right = GAME_WIDTH as i32 - width;
    for inset in 0..=right {
        let x = match direction {
            Direction::Right => inset,
            Direction::Left => right - inset,
        };
        // Ground masks exist only on the first scanline of each tile row.
        let entry_y = (0..GAME_HEIGHT as i32)
            .step_by(TILE_SIZE as usize)
            .filter(|&feet| {
                feet >= height && collision.find_mark_row(x, feet, feet_mask, 1).is_some()
            })
            .map(|feet| feet - height)
            .filter(|&y| {
                (y..y + height).all(|py| (x..x + width).all(|px| !collision.is_wall_at(px, py)))
            })
            .min_by_key(|&y| y.abs_diff(player.y));
        if let Some(y) = entry_y {
            let mut entrant = Player::new(x, y);
            entrant.direction = direction;
            return Some((next, entrant));
        }
    }
    None
}

/// Semi-transparent red for wall collision pixels.
const WALL_COLOR: Color = Color::new(1.0, 0.0, 0.0, 0.5);

/// Semi-transparent green for mark (ground) collision pixels.
const MARK_COLOR: Color = Color::new(0.0, 1.0, 0.0, 0.5);

/// Player collision box.
const PLAYER_BOX_COLOR: Color = Color::new(0.0, 0.4, 1.0, 0.7);

/// Ground test points.
const FEET_COLOR: Color = Color::new(1.0, 1.0, 0.0, 1.0);

/// Wall test points.
const WALL_TEST_COLOR: Color = Color::new(0.0, 1.0, 1.0, 1.0);

/// Active collision hit.
const HIT_COLOR: Color = Color::new(1.0, 0.0, 1.0, 1.0);

/// Enemy bounding box (no collision).
const ENEMY_BOX_COLOR: Color = Color::new(1.0, 1.0, 1.0, 0.4);

/// Enemy bounding box (overlapping player).
const ENEMY_HIT_COLOR: Color = Color::new(1.0, 0.0, 1.0, 0.8);

/// Fire projectile collision area.
const FIRE_BOX_COLOR: Color = Color::new(1.0, 0.8, 0.0, 0.7);

/// Player width.
const PLAYER_WIDTH: i32 = 16;
/// Player height.
const PLAYER_HEIGHT: i32 = 21;
/// Duck Y offset (matching combat.rs).
const DUCK_Y_OFFSET: i32 = 11;
/// Duck height reduction (matching combat.rs).
const DUCK_HEIGHT_REDUCTION: i32 = 9;

/// Draw the full collision debug overlay.
pub(crate) fn draw_collision_overlay(
    collision: &ScreenCollision<'_>,
    player: &Player,
    sprites: &PlayerSprites,
    enemies: &[Enemy],
    fire: &FireProjectile,
) {
    draw_background_masks(collision);
    draw_player_ground_debug(collision, player, sprites);
    draw_sprite_collision_debug(player, enemies, fire);
}

/// Draw wall (red) and mark (green) pixels for the background.
fn draw_background_masks(collision: &ScreenCollision<'_>) {
    let w = GAME_WIDTH as i32;
    let h = GAME_HEIGHT as i32;

    for y in 0..h {
        for x in 0..w {
            let wall = collision.is_wall_at(x, y);
            let mark = collision.is_mark_at(x, y);

            if wall && mark {
                draw_rectangle(x as f32, y as f32, 1.0, 1.0, Color::new(1.0, 1.0, 0.0, 0.5));
            } else if wall {
                draw_rectangle(x as f32, y as f32, 1.0, 1.0, WALL_COLOR);
            } else if mark {
                draw_rectangle(x as f32, y as f32, 1.0, 1.0, MARK_COLOR);
            }
        }
    }
}

/// Draw player ground/wall collision debug (feet mask, mark test points).
fn draw_player_ground_debug(
    collision: &ScreenCollision<'_>,
    player: &Player,
    sprites: &PlayerSprites,
) {
    let feet_y = player.feet_y();
    let mask = player.current_feet_mask(sprites);

    // Feet position line (yellow)
    draw_line(
        player.x as f32,
        feet_y as f32,
        (player.x + PLAYER_WIDTH) as f32,
        feet_y as f32,
        1.0,
        FEET_COLOR,
    );

    // Mark test points: 4 rows below feet
    draw_feet_mask_points(collision, player.x, feet_y, mask, true);
    // Wall test row at feet_y - 1
    draw_feet_mask_points(collision, player.x, feet_y, mask, false);
}

/// Draw sprite-vs-sprite collision debug:
/// - Player AABB (with duck compensation, matching combat.rs)
/// - Enemy AABBs (with blitword-adjusted width)
/// - Fire projectile AABB
/// - Highlight overlapping pairs
fn draw_sprite_collision_debug(player: &Player, enemies: &[Enemy], fire: &FireProjectile) {
    // Player collision box (matching combat.rs AABB)
    let (py, ph) = if player.ducking {
        (
            player.y + DUCK_Y_OFFSET,
            PLAYER_HEIGHT - DUCK_HEIGHT_REDUCTION,
        )
    } else {
        (player.y, PLAYER_HEIGHT)
    };
    let px = player.x;
    let pw = PLAYER_WIDTH;

    draw_rectangle_lines(
        px as f32,
        py as f32,
        pw as f32,
        ph as f32,
        1.0,
        PLAYER_BOX_COLOR,
    );

    // Enemy bounding boxes
    for enemy in enemies {
        if enemy.dead {
            continue;
        }
        let ex = enemy.x;
        let ey = enemy.y;
        let ew = (enemy.def.width_words as i32 - 1).max(1) * 16;
        let eh = enemy.def.height as i32;

        // Check overlap with player
        let overlaps_player = px < ex + ew && px + pw > ex && py < ey + eh && py + ph > ey;

        // Check overlap with fire
        let overlaps_fire = fire.active && {
            let fx = fire.x;
            let fy = fire.y;
            fx < ex + ew && fx + 16 > ex && fy < ey + eh && fy + 2 > ey
        };

        let box_color = if overlaps_player || overlaps_fire {
            ENEMY_HIT_COLOR
        } else {
            enemy_type_color(enemy.def.enemy_type)
        };

        draw_rectangle_lines(ex as f32, ey as f32, ew as f32, eh as f32, 1.0, box_color);

        // Show enemy type label
        if overlaps_player {
            draw_text(
                format!("{:?}", enemy.def.enemy_type),
                ex as f32,
                (ey - 2) as f32,
                8.0,
                ENEMY_HIT_COLOR,
            );
        }
    }

    // Fire projectile collision box
    if fire.active {
        draw_rectangle_lines(fire.x as f32, fire.y as f32, 16.0, 2.0, 1.0, FIRE_BOX_COLOR);
    }
}

/// Color for enemy bounding box based on type.
fn enemy_type_color(etype: EnemyType) -> Color {
    match etype {
        EnemyType::Enemy => Color::new(1.0, 0.3, 0.3, 0.5),
        EnemyType::Hurt => Color::new(1.0, 0.0, 0.0, 0.5),
        EnemyType::Coin => Color::new(1.0, 1.0, 0.0, 0.5),
        EnemyType::Health => Color::new(0.0, 1.0, 0.0, 0.5),
        EnemyType::Exit => Color::new(1.0, 1.0, 1.0, 0.5),
        EnemyType::FollowX | EnemyType::FollowY => Color::new(0.5, 0.5, 1.0, 0.4),
        EnemyType::Ride | EnemyType::RideAndFollow => Color::new(0.3, 0.3, 1.0, 0.4),
        EnemyType::Dummy => Color::new(0.5, 0.5, 0.5, 0.3),
        _ => ENEMY_BOX_COLOR,
    }
}

/// Draw feet mask test points for mark or wall checks.
fn draw_feet_mask_points(
    collision: &ScreenCollision<'_>,
    x: i32,
    feet_y: i32,
    mask: FeetMask,
    is_mark_check: bool,
) {
    if is_mark_check {
        for dy in 0..4 {
            let ty = feet_y + dy;
            for dx in mask.pixel_offsets() {
                let tx = x + dx;
                let hit = collision.is_mark_at(tx, ty);
                let color = if hit { HIT_COLOR } else { FEET_COLOR };
                let size = if hit { 2.0 } else { 1.0 };
                draw_rectangle(
                    tx as f32 - (size - 1.0) / 2.0,
                    ty as f32 - (size - 1.0) / 2.0,
                    size,
                    size,
                    color,
                );
            }
        }
    } else {
        let wall_y = feet_y - 1;
        for dx in mask.pixel_offsets() {
            let tx = x + dx;
            let hit = collision.is_wall_at(tx, wall_y);
            let color = if hit { HIT_COLOR } else { WALL_TEST_COLOR };
            let size = if hit { 2.0 } else { 1.0 };
            draw_rectangle(
                tx as f32 - (size - 1.0) / 2.0,
                wall_y as f32 - (size - 1.0) / 2.0,
                size,
                size,
                color,
            );
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::level::LevelId;

    #[test]
    fn debug_navigation_enters_each_room_from_the_correct_edge() {
        let image = crate::assets::load_image("level1/background1.png").unwrap();
        let tiles = TileCollisionData::from_tileset(&image);
        let player = Player::new(160, 95);
        let standing_mask = |name| {
            FeetMask::from_sprite_frame(
                &crate::assets::load_image(&format!("sprites/player_walk_{name}.png")).unwrap(),
                0,
                PLAYER_HEIGHT as usize,
            )
        };
        let left = standing_mask("left");
        let right = standing_mask("right");
        for id in [LevelId::First, LevelId::Second] {
            let level = Level::load(id).unwrap();
            let last = level.screens.len() - 1;
            for i in 0..last {
                for (from, direction, to) in
                    [(i, Direction::Right, i + 1), (i + 1, Direction::Left, i)]
                {
                    let mask = if direction == Direction::Right {
                        right
                    } else {
                        left
                    };
                    let (screen, entrant) =
                        screen_entry(&level, ScreenIndex(from), &player, direction, &tiles, mask)
                            .unwrap();
                    assert_eq!(screen, ScreenIndex(to));
                    if id == LevelId::Second && to == 12 {
                        assert_eq!((entrant.x, entrant.y), (132, 178));
                        continue;
                    }
                    let distance = match direction {
                        Direction::Right => entrant.x,
                        Direction::Left => GAME_WIDTH as i32 - PLAYER_WIDTH - entrant.x,
                    };
                    assert!(
                        distance <= PLAYER_WIDTH,
                        "{id:?} room {to} inset {distance}"
                    );
                    let map = ScreenCollision::new(&level.screens[to].map, &tiles);
                    assert_eq!(
                        map.find_mark_row(entrant.x, entrant.feet_y(), mask, 1),
                        Some(0)
                    );
                    for x in entrant.x..entrant.x + PLAYER_WIDTH {
                        for y in entrant.y..entrant.feet_y() {
                            assert!(!map.is_wall_at(x, y));
                        }
                    }
                }
            }
            assert!(
                screen_entry(
                    &level,
                    ScreenIndex(0),
                    &player,
                    Direction::Left,
                    &tiles,
                    left
                )
                .is_none()
            );
            assert!(
                screen_entry(
                    &level,
                    ScreenIndex(last),
                    &player,
                    Direction::Right,
                    &tiles,
                    right
                )
                .is_none()
            );
        }
    }
}
