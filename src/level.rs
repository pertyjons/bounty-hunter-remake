use serde::Deserialize;

use crate::types::TileIndex;

/// A screen's tile map — 40x25 grid of tile indices.
#[derive(Deserialize)]
pub(crate) struct TileMap {
    #[allow(dead_code)]
    tile_width: u32,
    #[allow(dead_code)]
    tile_height: u32,
    #[allow(dead_code)]
    map_width: u32,
    #[allow(dead_code)]
    map_height: u32,
    pub(crate) tiles: Vec<TileIndex>,
}

pub(crate) fn load_map(path: &str) -> Result<TileMap, String> {
    let contents = crate::assets::text(path).ok_or_else(|| format!("Failed to read map {path}"))?;
    ron::from_str(contents).map_err(|e| format!("Failed to parse map {path}: {e}"))
}

/// Level data: grid of screens with metadata.
/// Matches mission.i level structure (Level1.1.asm lines 11-19).
pub(crate) struct Level {
    /// All screen maps in row-major order.
    pub(crate) screens: Vec<TileMap>,
    /// Grid width in screens.
    pub(crate) x_size: usize,
    /// Grid height in screens.
    pub(crate) y_size: usize,
    /// Starting screen index (0-based).
    pub(crate) start_screen: usize,
    /// Player start X position.
    pub(crate) start_x: i32,
    /// Player start Y position.
    pub(crate) start_y: i32,
}

impl Level {
    /// Load Level 1 (3x3 grid, 9 screens).
    pub(crate) fn load_level1() -> Result<Self, String> {
        let screens: Vec<TileMap> = (1..=9)
            .map(|i| load_map(&format!("levels/level1/maps/screen{i}.ron")))
            .collect::<Result<Vec<_>, _>>()?;

        Ok(Self {
            screens,
            x_size: 3,
            y_size: 3,
            start_screen: 3, // Screen4 (middle-left, from Level1.1.asm line 16)
            start_x: 200,    // From Level1.1.asm line 18
            start_y: 160,
        })
    }

    /// Current screen column (0-based).
    pub(crate) fn screen_col(&self, screen: usize) -> usize {
        screen % self.x_size
    }

    /// Current screen row (0-based).
    pub(crate) fn screen_row(&self, screen: usize) -> usize {
        screen / self.x_size
    }

    /// Check if the player can transition right from this screen.
    pub(crate) fn can_go_right(&self, screen: usize) -> bool {
        self.screen_col(screen) < self.x_size - 1
    }

    /// Check if the player can transition left from this screen.
    pub(crate) fn can_go_left(&self, screen: usize) -> bool {
        self.screen_col(screen) > 0
    }

    /// Check if the player can transition up from this screen.
    pub(crate) fn can_go_up(&self, screen: usize) -> bool {
        self.screen_row(screen) > 0
    }

    /// Check if the player can transition down from this screen.
    pub(crate) fn can_go_down(&self, screen: usize) -> bool {
        self.screen_row(screen) < self.y_size - 1
    }
}
