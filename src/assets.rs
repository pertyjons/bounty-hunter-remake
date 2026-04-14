//! Embedded asset store. All files under `assets/` are baked into the binary
//! at compile time so the final executable is fully self-contained — no
//! external data directory is required at runtime.

use include_dir::{Dir, include_dir};
use macroquad::prelude::*;

/// Root of the embedded asset tree (paths are relative to `assets/`).
pub(crate) static ASSETS: Dir<'_> = include_dir!("$CARGO_MANIFEST_DIR/assets");

/// Raw bytes for an embedded asset. `path` is relative to `assets/`,
/// e.g. `"level1/background1.png"`.
pub(crate) fn bytes(path: &str) -> Option<&'static [u8]> {
    ASSETS.get_file(path).map(|f| f.contents())
}

/// UTF-8 contents for an embedded text asset (RON etc.).
pub(crate) fn text(path: &str) -> Option<&'static str> {
    ASSETS.get_file(path).and_then(|f| f.contents_utf8())
}

/// Decode an embedded PNG into a macroquad `Image`.
pub(crate) fn load_image(path: &str) -> Result<Image, String> {
    let data = bytes(path).ok_or_else(|| format!("embedded asset not found: {path}"))?;
    Image::from_file_with_format(data, None).map_err(|e| format!("decode {path}: {e}"))
}

/// Decode an embedded PNG into a GPU `Texture2D` (nearest-neighbour filter).
pub(crate) fn load_texture(path: &str) -> Option<Texture2D> {
    let data = bytes(path)?;
    let tex = Texture2D::from_file_with_format(data, None);
    tex.set_filter(FilterMode::Nearest);
    Some(tex)
}
