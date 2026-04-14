use macroquad::prelude::*;

use crate::enemy::Enemy;
use crate::level::TileMap;
use crate::sprites::SpriteCache;
use crate::types::{MAP_COLS, MAP_ROWS, TILE_SIZE};

pub(crate) fn draw_tilemap(tileset: &Texture2D, map: &TileMap) {
    let tile_px = TILE_SIZE as f32;

    for row in 0..MAP_ROWS {
        for col in 0..MAP_COLS {
            let tile = map.tiles[row * MAP_COLS + col];

            let src_x = tile.tileset_col() as f32 * tile_px;
            let src_y = tile.tileset_row() as f32 * tile_px;
            let dst_x = col as f32 * tile_px;
            let dst_y = row as f32 * tile_px;

            draw_texture_ex(
                tileset,
                dst_x,
                dst_y,
                WHITE,
                DrawTextureParams {
                    source: Some(Rect::new(src_x, src_y, tile_px, tile_px)),
                    ..Default::default()
                },
            );
        }
    }
}

/// Draw enemies using their sprite textures.
/// Sprite sheets are vertical: frames stacked top-to-bottom,
/// each frame is PNG_width x enemy_height pixels.
pub(crate) fn draw_enemies(enemies: &[Enemy], sprite_cache: &SpriteCache) {
    for enemy in enemies {
        if enemy.dead {
            continue;
        }
        if let Some(tex) = sprite_cache.get_texture(&enemy.def.sprite) {
            let frame_w = tex.width();
            let frame_h = enemy.def.height as f32;
            let src_y = enemy.render_frame() as f32 * frame_h;

            draw_texture_ex(
                tex,
                enemy.x as f32,
                enemy.y as f32,
                WHITE,
                DrawTextureParams {
                    source: Some(Rect::new(0.0, src_y, frame_w, frame_h)),
                    ..Default::default()
                },
            );
        }
    }
}
