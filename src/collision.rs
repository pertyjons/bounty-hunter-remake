use macroquad::prelude::Image;

use crate::level::TileMap;
use crate::player::{Direction, FeetMask};
use crate::types::{GAME_HEIGHT, GAME_WIDTH, MAP_COLS, MAP_ROWS, TILE_SIZE, TileIndex};

/// Per-tile collision bitmasks: 8 bytes wall + 8 bytes mark.
const BYTES_PER_TILE: usize = 16;

/// Background color: palette index 0 = black (0, 0, 0).
/// In the original Amiga format, color 0 is always transparent/background.
const BG_COLOR: (u8, u8, u8) = (0, 0, 0);

/// Mark color: palette index 1 = white (255, 255, 255).
/// From original ASM FixMasks: mark = bp0 AND NOT(bp1 OR bp2) = color 1 only.
const MARK_COLOR: (u8, u8, u8) = (255, 255, 255);

/// Pre-computed collision data for the entire tileset.
pub(crate) struct TileCollisionData {
    data: Vec<u8>,
}

impl TileCollisionData {
    /// Generate collision data from the tileset image.
    ///
    /// Replicates the original FixMasks routine (MissionAD40+.asm lines 1846-1877):
    ///
    /// **Wall** (all 200 scanlines): any non-background pixel.
    /// Formula: bp0 OR bp1 OR bp2 = any color except 0.
    ///
    /// **Mark** (row 0 only, with $FF byte check): color 1 (white) pixels only.
    /// Formula: bp0 AND NOT(bp1 OR bp2) = only color index 1.
    /// The $FF check means all 8 pixels in a tile row must be mark;
    /// if any single pixel is not color 1, the entire byte is cleared.
    /// Only the first scanline of each tile row is processed (matching
    /// FixMasks which processes 25 tile rows with stride 64*24 in source).
    pub(crate) fn from_tileset(image: &Image) -> Self {
        let img_w = image.width();
        let img_h = image.height();
        let tile_cols = img_w / TILE_SIZE as usize;
        let tile_rows = img_h / TILE_SIZE as usize;
        let num_tiles = tile_cols * tile_rows;
        let mut data = vec![0u8; num_tiles * BYTES_PER_TILE];

        for tile_row in 0..tile_rows {
            for tile_col in 0..tile_cols {
                let tile_idx = tile_row * tile_cols + tile_col;
                let base_x = tile_col * TILE_SIZE as usize;
                let base_y = tile_row * TILE_SIZE as usize;

                for py in 0..TILE_SIZE as usize {
                    let mut wall_byte: u8 = 0;
                    let mut mark_byte: u8 = 0;

                    for px in 0..TILE_SIZE as usize {
                        let pixel = image.get_pixel((base_x + px) as u32, (base_y + py) as u32);
                        let r = (pixel.r * 255.0) as u8;
                        let g = (pixel.g * 255.0) as u8;
                        let b = (pixel.b * 255.0) as u8;
                        let a = (pixel.a * 255.0) as u8;
                        let bit = 7 - px;

                        let is_background =
                            (r == BG_COLOR.0 && g == BG_COLOR.1 && b == BG_COLOR.2) || a == 0;

                        if !is_background {
                            wall_byte |= 1 << bit;
                        }

                        if !is_background
                            && r == MARK_COLOR.0
                            && g == MARK_COLOR.1
                            && b == MARK_COLOR.2
                        {
                            mark_byte |= 1 << bit;
                        }
                    }

                    // Wall: store for all 8 rows (matching WallMask's 200-row loop)
                    data[tile_idx * BYTES_PER_TILE + py] = wall_byte;

                    // Mark: only row 0, with $FF byte check (FixMasks lines 1855-1857)
                    if py == 0 {
                        data[tile_idx * BYTES_PER_TILE + 8] =
                            if mark_byte == 0xFF { 0xFF } else { 0x00 };
                    }
                }
            }
        }

        Self { data }
    }

    fn is_wall(&self, tile: TileIndex, px: u32, py: u32) -> bool {
        let offset = tile.0 as usize * BYTES_PER_TILE + py as usize;
        if offset >= self.data.len() {
            return false;
        }
        let byte = self.data[offset];
        let bit = 7 - px;
        (byte >> bit) & 1 != 0
    }

    fn is_mark(&self, tile: TileIndex, px: u32, py: u32) -> bool {
        let offset = tile.0 as usize * BYTES_PER_TILE + 8 + py as usize;
        if offset >= self.data.len() {
            return false;
        }
        let byte = self.data[offset];
        let bit = 7 - px;
        (byte >> bit) & 1 != 0
    }
}

/// Screen-level collision queries.
///
/// All coordinates are in pixel space (0..320 x 0..200).
/// Uses integer coordinates throughout, matching the original's word-sized positions.
pub(crate) struct ScreenCollision<'a> {
    map: &'a TileMap,
    tiles: &'a TileCollisionData,
}

impl<'a> ScreenCollision<'a> {
    pub(crate) fn new(map: &'a TileMap, tiles: &'a TileCollisionData) -> Self {
        Self { map, tiles }
    }

    fn get_tile_at(&self, x: i32, y: i32) -> Option<TileIndex> {
        if x < 0 || y < 0 || x >= GAME_WIDTH as i32 || y >= GAME_HEIGHT as i32 {
            return None;
        }
        let col = x as usize / TILE_SIZE as usize;
        let row = y as usize / TILE_SIZE as usize;
        if col >= MAP_COLS || row >= MAP_ROWS {
            return None;
        }
        Some(self.map.tiles[row * MAP_COLS + col])
    }

    /// TestRullband samples three adjacent tiles on the row containing the feet.
    pub(crate) fn conveyor_at(&self, x: i32, feet_y: i32) -> Option<Direction> {
        const LEFT_BELT: TileIndex = TileIndex(1240);
        const RIGHT_BELT: TileIndex = TileIndex(1241);
        let mut direction = None;
        for column in 0..3 {
            match self.get_tile_at(x.max(0) + column * TILE_SIZE as i32, feet_y) {
                Some(LEFT_BELT) => return Some(Direction::Left),
                Some(RIGHT_BELT) => direction = Some(Direction::Right),
                _ => {}
            }
        }
        direction
    }

    pub(crate) fn is_wall_at(&self, x: i32, y: i32) -> bool {
        if let Some(tile) = self.get_tile_at(x, y) {
            let px = x as u32 % TILE_SIZE;
            let py = y as u32 % TILE_SIZE;
            self.tiles.is_wall(tile, px, py)
        } else {
            false
        }
    }

    pub(crate) fn is_mark_at(&self, x: i32, y: i32) -> bool {
        if let Some(tile) = self.get_tile_at(x, y) {
            let px = x as u32 % TILE_SIZE;
            let py = y as u32 % TILE_SIZE;
            self.tiles.is_mark(tile, px, py)
        } else {
            false
        }
    }

    /// Find mark (ground) within `max_rows` below `feet_y`.
    ///
    /// Equivalent to the original TestMark's 4-row check (MissionAD40+.asm lines 504-521).
    /// Uses the actual FeetMask to test only pixels where the sprite has feet,
    /// matching the original which ANDs FeetMask against MarkMask.
    ///
    /// Returns `Some(dy)` where dy is the row offset (0..max_rows) where mark was found,
    /// or `None` if no mark within range.
    pub(crate) fn find_mark_row(
        &self,
        x: i32,
        feet_y: i32,
        mask: FeetMask,
        max_rows: i32,
    ) -> Option<i32> {
        for dy in 0..max_rows {
            let test_y = feet_y + dy;
            for dx in mask.pixel_offsets() {
                if self.is_mark_at(x + dx, test_y) {
                    return Some(dy);
                }
            }
        }
        None
    }

    /// Check horizontal wall collision at the feet level using the FeetMask.
    ///
    /// Equivalent to TestWalls (MissionAD40+.asm lines 534-578):
    /// - Tests at Y = feet_y - 1 (spr_YPos + spr_Hight - 1)
    /// - Uses the actual FeetMask to test only where the sprite has feet pixels
    /// - The original ANDs the FeetMask against 3 bytes of WallMask at this position
    ///
    /// There is NO wall check at the body/head level — only the feet row.
    /// There is NO ceiling check during jumps.
    pub(crate) fn wall_at_feet(&self, x: i32, feet_y: i32, mask: FeetMask) -> bool {
        let check_y = feet_y - 1;
        for dx in mask.pixel_offsets() {
            if self.is_wall_at(x + dx, check_y) {
                return true;
            }
        }
        false
    }
}
