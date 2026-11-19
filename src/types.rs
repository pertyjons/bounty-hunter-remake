//! Domain newtypes for type-safe game logic.

use serde::Deserialize;

/// Tile index into the tileset (0–1279).
#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, Deserialize)]
#[serde(transparent)]
#[must_use]
pub(crate) struct TileIndex(pub(crate) u16);

impl TileIndex {
    /// Column in the tileset image (0-based).
    pub(crate) fn tileset_col(self) -> usize {
        self.0 as usize % TILESET_COLS
    }

    /// Row in the tileset image (0-based).
    pub(crate) fn tileset_row(self) -> usize {
        self.0 as usize / TILESET_COLS
    }
}

/// Screen index within a level's grid (0-based).
#[allow(dead_code)]
#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
#[must_use]
pub(crate) struct ScreenIndex(pub(crate) usize);

/// Projectile kills on this screen during the current level.
#[derive(Debug, Clone, Copy, Default, PartialEq, Eq)]
#[must_use]
pub(crate) struct ScreenKills(pub(crate) u16);

/// Player score.
#[derive(Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Hash)]
#[must_use]
pub(crate) struct Score(pub(crate) u32);

/// Number of lives remaining.
#[derive(Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Hash)]
#[must_use]
pub(crate) struct Lives(pub(crate) u16);

/// Firepower level (0–126).
#[derive(Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Hash)]
#[must_use]
pub(crate) struct FirePower(pub(crate) u16);

// ---------------------------------------------------------------------------
// Audio newtypes
// ---------------------------------------------------------------------------

/// Identifier for a sound effect.
#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
#[must_use]
pub(crate) enum SfxId {
    BountyDie,
    DieEnemy,
    EnemyShoot,
    GetCoin,
    GetHealth,
    Jump,
    Step,
    WallShoot,
}

impl SfxId {
    /// Total number of SFX variants.
    pub(crate) const COUNT: usize = 8;

    /// Convert to a table index in the range 0..COUNT.
    pub(crate) fn index(self) -> usize {
        self as usize
    }

    /// Asset basename (without extension) for this SFX.
    pub(crate) fn asset_name(self) -> &'static str {
        match self {
            Self::BountyDie => "bountydie",
            Self::DieEnemy => "dieenemy",
            Self::EnemyShoot => "enemyshoot",
            Self::GetCoin => "getcoin",
            Self::GetHealth => "gethealth",
            Self::Jump => "jump",
            Self::Step => "step",
            Self::WallShoot => "wallshoot",
        }
    }

    /// All SFX variants in declaration order.
    pub(crate) fn all() -> [Self; Self::COUNT] {
        [
            Self::BountyDie,
            Self::DieEnemy,
            Self::EnemyShoot,
            Self::GetCoin,
            Self::GetHealth,
            Self::Jump,
            Self::Step,
            Self::WallShoot,
        ]
    }
}

/// Identifier for a music track.
#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
#[must_use]
pub(crate) enum MusicId {
    Intromus,
    Level1,
    Level2,
    Outro,
}

impl MusicId {
    /// Total number of music variants.
    pub(crate) const COUNT: usize = 4;

    /// Convert to a table index in the range 0..COUNT.
    pub(crate) fn index(self) -> usize {
        self as usize
    }

    /// All music variants in declaration order.
    pub(crate) fn all() -> [Self; Self::COUNT] {
        [Self::Intromus, Self::Level1, Self::Level2, Self::Outro]
    }

    /// Asset basename (without extension) for this track.
    pub(crate) fn asset_name(self) -> &'static str {
        match self {
            Self::Intromus => "intromus",
            Self::Level1 => "level1",
            Self::Level2 => "level2",
            Self::Outro => "outro",
        }
    }
}

/// A normalized volume in the range 0.0..=1.0.
#[derive(Debug, Clone, Copy, PartialEq)]
#[must_use]
pub(crate) struct Volume(pub(crate) f32);

impl Volume {
    /// Full volume.
    pub(crate) const FULL: Self = Self(1.0);

    /// Clamp the underlying value to 0.0..=1.0.
    pub(crate) fn clamped(self) -> Self {
        Self(self.0.clamp(0.0, 1.0))
    }

    pub(crate) fn as_f32(self) -> f32 {
        self.0
    }
}

/// A sample rate in hertz.
#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
#[must_use]
pub(crate) struct SampleRate(pub(crate) u32);

impl SampleRate {
    pub(crate) fn as_u32(self) -> u32 {
        self.0
    }

    pub(crate) fn as_f32(self) -> f32 {
        self.0 as f32
    }
}

/// Orderlist start position for a music track (Amiga `MusicStartPos` parity).
#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
#[must_use]
pub(crate) struct MusicStartPos(pub(crate) u16);

impl MusicStartPos {
    pub(crate) fn as_u32(self) -> u32 {
        u32::from(self.0)
    }
}

// ---------------------------------------------------------------------------
// Constants
// ---------------------------------------------------------------------------

/// Maximum number of lives.
pub(crate) const MAX_LIVES: u16 = 6;

/// Maximum firepower value.
pub(crate) const MAX_FIREPOWER: u16 = 126;

/// Native game resolution width in pixels.
pub(crate) const GAME_WIDTH: u32 = 320;

/// Native game resolution height in pixels (play area only).
pub(crate) const GAME_HEIGHT: u32 = 200;

/// Total framebuffer height (full-height default display).
pub(crate) const FRAMEBUFFER_HEIGHT: u32 = 256;

/// Default window scale factor.
pub(crate) const WINDOW_SCALE: u32 = 3;

/// Tile dimensions in pixels.
pub(crate) const TILE_SIZE: u32 = 8;

/// Number of tile columns in a screen map.
pub(crate) const MAP_COLS: usize = 40;

/// Number of tile rows in a screen map.
pub(crate) const MAP_ROWS: usize = 25;

/// Number of tile columns in the tileset image.
pub(crate) const TILESET_COLS: usize = 40;

/// Target frame rate (PAL timing).
#[allow(dead_code)]
pub(crate) const TARGET_FPS: u32 = 50;
