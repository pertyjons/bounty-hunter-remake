use std::collections::HashMap;

use macroquad::prelude::*;

use crate::assets::ASSETS;
use crate::level::Level;

/// A loaded sprite with both GPU texture (for rendering) and CPU image (for pixel collision).
pub(crate) struct SpriteData {
    pub(crate) texture: Texture2D,
    pub(crate) image: Image,
}

/// Cache of loaded enemy sprite data, keyed by sprite name.
pub(crate) struct SpriteCache {
    sprites: HashMap<String, SpriteData>,
}

/// Build a case-insensitive lookup map from the embedded `level1/` asset dir.
fn build_filename_map() -> HashMap<String, String> {
    let mut map = HashMap::new();
    let Some(dir) = ASSETS.get_dir("level1") else {
        return map;
    };
    for file in dir.files() {
        let fname = file
            .path()
            .file_name()
            .and_then(|n| n.to_str())
            .unwrap_or("");
        if let Some(stem) = fname.strip_suffix(".png") {
            map.insert(stem.to_lowercase(), fname.to_string());
        }
    }
    map
}

/// Resolve a RON sprite name to the embedded asset path (relative to `assets/`).
fn resolve_sprite_path(name: &str, filenames: &HashMap<String, String>) -> Option<String> {
    let lookup = if name == "ppp3" { "3ppp" } else { name };
    let key = lookup.to_lowercase();
    filenames.get(&key).map(|fname| format!("level1/{fname}"))
}

impl SpriteCache {
    /// Load all sprite data needed for a level's enemies.
    pub(crate) fn load(level: &Level) -> Result<Self, String> {
        let filenames = build_filename_map();
        let mut sprites = HashMap::new();

        for name in level.sprite_names() {
            if sprites.contains_key(name) {
                continue;
            }
            let path = resolve_sprite_path(name, &filenames)
                .ok_or_else(|| format!("Sprite file not found for '{name}'"))?;
            let image = crate::assets::load_image(&path)?;
            let texture = Texture2D::from_image(&image);
            texture.set_filter(FilterMode::Nearest);
            sprites.insert(name.to_owned(), SpriteData { texture, image });
        }
        Ok(Self { sprites })
    }

    /// Get a texture by sprite name (for rendering).
    pub(crate) fn get_texture(&self, name: &str) -> Option<&Texture2D> {
        self.sprites.get(name).map(|s| &s.texture)
    }

    /// Get image data by sprite name (for pixel collision).
    pub(crate) fn get_image(&self, name: &str) -> Option<&Image> {
        self.sprites.get(name).map(|s| &s.image)
    }
}
