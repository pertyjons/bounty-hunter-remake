use serde::Deserialize;

use crate::enemy::{Enemy, load_enemy_data};
use crate::types::{MusicId, ScreenIndex, ScreenKills, TileIndex};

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

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub(crate) enum LevelId {
    First,
    Second,
}

impl LevelId {
    pub(crate) fn music(self) -> MusicId {
        match self {
            Self::First => MusicId::Level1,
            Self::Second => MusicId::Level2,
        }
    }

    pub(crate) fn next(self) -> Option<Self> {
        match self {
            Self::First => Some(Self::Second),
            Self::Second => None,
        }
    }
}

pub(crate) struct Screen {
    pub(crate) map: TileMap,
    pub(crate) enemies: Vec<Enemy>,
    pub(crate) kills: ScreenKills,
    slot: ScreenIndex,
}

pub(crate) struct Level {
    pub(crate) id: LevelId,
    pub(crate) screens: Vec<Screen>,
    width: usize,
    pub(crate) start_screen: ScreenIndex,
    pub(crate) start_x: i32,
    pub(crate) start_y: i32,
}

impl Level {
    pub(crate) fn load(id: LevelId) -> Result<Self, String> {
        // Grid slots in map-file order. Map 2.13 is the bonus room above map 2.5.
        let (directory, slots, width, start_screen, start_x, start_y): (_, &[usize], _, _, _, _) =
            match id {
                LevelId::First => (
                    "level1",
                    &[0, 1, 2, 3, 4, 5, 6, 7, 8],
                    3,
                    ScreenIndex(3),
                    200,
                    160,
                ),
                LevelId::Second => (
                    "level2",
                    &[12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 4],
                    12,
                    ScreenIndex(0),
                    80,
                    60,
                ),
            };
        let mut definitions = load_enemy_data(&format!("levels/{directory}/screens.ron"))?;
        let mut screens = Vec::with_capacity(slots.len());
        for (index, &slot) in slots.iter().enumerate() {
            let number = index + 1;
            let map = load_map(&format!("levels/{directory}/maps/screen{number}.ron"))?;
            let data = definitions
                .screens
                .remove(&(number as u32))
                .ok_or_else(|| format!("Missing enemies for {directory} screen {number}"))?;
            screens.push(Screen {
                map,
                enemies: data.enemies.into_iter().map(Enemy::from_def).collect(),
                kills: ScreenKills::default(),
                slot: ScreenIndex(slot),
            });
        }
        Ok(Self {
            id,
            screens,
            width,
            start_screen,
            start_x,
            start_y,
        })
    }

    pub(crate) fn sprite_names(&self) -> impl Iterator<Item = &str> + '_ {
        self.screens
            .iter()
            .flat_map(|screen| screen.enemies.iter().map(|e| e.def.sprite.as_str()))
    }

    pub(crate) fn neighbor(
        &self,
        current: ScreenIndex,
        dx: isize,
        dy: isize,
    ) -> Option<ScreenIndex> {
        let slot = self.screens[current.0].slot.0;
        let x = (slot % self.width).checked_add_signed(dx)?;
        let y = (slot / self.width).checked_add_signed(dy)?;
        if x >= self.width {
            return None;
        }
        self.screens
            .iter()
            .position(|s| s.slot.0 == y * self.width + x)
            .map(ScreenIndex)
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::enemy::{EnemyType, ScriptEvent};
    use crate::types::MusicStartPos;

    #[test]
    fn boss_doors_wait_for_projectile_kills_then_change_music() {
        for (id, index, required, intro, victory) in [
            (LevelId::First, 6, 5, 34, 42),
            (LevelId::Second, 10, 11, 24, 39),
        ] {
            let mut level = Level::load(id).unwrap();
            let room = &mut level.screens[index];
            let events: Vec<_> = room
                .enemies
                .iter_mut()
                .filter_map(|e| e.update(room.kills))
                .collect();
            assert_eq!(events, [ScriptEvent::StopMusic]);
            let events: Vec<_> = room
                .enemies
                .iter_mut()
                .filter_map(|e| e.update(room.kills))
                .collect();
            assert_eq!(events, [ScriptEvent::PlayMusic(MusicStartPos(intro))]);

            let door = room
                .enemies
                .iter()
                .position(|e| e.def.sprite.eq_ignore_ascii_case("door"))
                .unwrap();
            for index in 0..room.enemies.len() {
                let target = &mut room.enemies[index];
                if target.def.enemy_type != EnemyType::Enemy {
                    continue;
                }
                let hits = target.def.hits;
                for hit in 1..=hits {
                    assert_eq!(target.hit_by_shot(&mut room.kills), hit == hits);
                }
                assert_eq!(room.enemies[door].update(room.kills), None);
                assert!(!room.enemies[door].dead);
            }
            assert_eq!(room.kills, ScreenKills(required));
            let door = &mut room.enemies[door];
            assert_eq!(door.update(room.kills), Some(ScriptEvent::StopMusic));
            assert_eq!(
                door.update(room.kills),
                Some(ScriptEvent::PlayMusic(MusicStartPos(victory)))
            );
            assert_eq!(door.update(room.kills), None);
            assert!(door.dead);
        }
    }

    #[test]
    fn first_exit_leads_to_second_level_with_connected_bonus_room() {
        let first = Level::load(LevelId::First).unwrap();
        assert!(
            first
                .screens
                .iter()
                .flat_map(|s| &s.enemies)
                .any(|e| e.def.enemy_type == EnemyType::Exit)
        );
        let level = Level::load(first.id.next().unwrap()).unwrap();
        assert_eq!(
            (level.start_screen, level.start_x, level.start_y),
            (ScreenIndex(0), 80, 60)
        );
        assert_eq!(level.id.music(), MusicId::Level2);
        assert_eq!(level.screens.len(), 13);
        for i in 0..12 {
            assert_eq!(
                level.neighbor(ScreenIndex(i), 1, 0),
                (i < 11).then_some(ScreenIndex(i + 1))
            );
            assert_eq!(
                level.neighbor(ScreenIndex(i), 0, -1),
                (i == 4).then_some(ScreenIndex(12))
            );
        }
        assert_eq!(level.neighbor(ScreenIndex(12), 0, 1), Some(ScreenIndex(4)));
        for room in level.screens {
            assert_eq!(room.map.tiles.len(), 1000);
            assert!(room.map.tiles.iter().all(|tile| tile.0 < 1280));
        }
    }

    #[test]
    fn boss_limbs_have_individual_frames_and_follow_the_head() {
        let mut level = Level::load(LevelId::First).unwrap();
        let mut parts: Vec<_> = level.screens[6]
            .enemies
            .iter_mut()
            .filter(|e| e.def.enemy_type == EnemyType::Enemy)
            .collect();
        let (head, limbs) = parts.split_last_mut().unwrap();
        assert_eq!(head.def.sprite, "Boss");
        let offsets = [(2, 22), (12, 22), (-16, 10), (10, 10)];
        assert_eq!(limbs.len(), offsets.len());
        for limb in limbs.iter() {
            let path = format!("level1/{}.png", limb.def.sprite.to_lowercase());
            let image = crate::assets::load_image(&path).unwrap();
            assert_eq!(image.width(), usize::from(limb.def.width_words - 1) * 16);
            let height = usize::from(limb.def.height);
            assert_eq!(image.height(), height * 8);
            for frame in image.get_image_data().chunks_exact(height * image.width()) {
                assert!(frame.iter().any(|pixel| pixel[3] != 0));
            }
        }
        for _ in 0..1000 {
            head.update(ScreenKills(0));
            for (limb, (dx, dy)) in limbs.iter_mut().zip(offsets) {
                limb.update(ScreenKills(0));
                assert_eq!((limb.x, limb.y), (head.x + dx, head.y + dy));
            }
        }
    }

    #[test]
    fn suspended_diggers_lower_and_retract_under_the_first_level_two_platform() {
        let mut level = Level::load(LevelId::Second).unwrap();
        let mut diggers: Vec<_> = level.screens[0]
            .enemies
            .iter_mut()
            .filter(|e| e.def.sprite == "Trollie")
            .collect();
        assert_eq!(diggers.len(), 6);
        let sheet = crate::assets::load_image("level1/trollie.png").unwrap();
        assert_eq!((sheet.width(), sheet.height()), (16, 30 * 64));
        for digger in &mut diggers {
            let mut extended = false;
            let mut retracted = false;
            for _ in 0..360 {
                digger.update(ScreenKills(0));
                let start = usize::from(digger.render_frame()) * 64 * sheet.width();
                let pixels = &sheet.get_image_data()[start..start + 64 * sheet.width()];
                let bottom = pixels
                    .chunks_exact(sheet.width())
                    .rposition(|row| row.iter().any(|p| p[3] != 0))
                    .unwrap();
                extended |= bottom >= 58;
                retracted |= extended && bottom <= 22;
            }
            assert!(extended && retracted);
        }
    }

    #[test]
    fn health_pickup_beam_switches_from_emitter_to_three_visible_frames() {
        let mut level = Level::load(LevelId::Second).unwrap();
        let beam = level.screens[4]
            .enemies
            .iter_mut()
            .find(|e| e.def.sprite == "ElectroDown" && (e.x, e.y) == (8, 163))
            .unwrap();
        let sheet = crate::assets::load_image("level1/ElectroDown.png").unwrap();
        assert_eq!((sheet.width(), sheet.height()), (16, 124));
        for _ in 0..720 {
            beam.update(ScreenKills(0));
            assert_eq!(beam.render_frame(), 0);
        }
        let mut seen = [false; 4];
        for _ in 0..18 {
            beam.update(ScreenKills(0));
            let frame = usize::from(beam.render_frame());
            seen[frame] = true;
            let last_row = (frame * 31 + 30) * sheet.width();
            assert!(
                sheet.get_image_data()[last_row..last_row + sheet.width()]
                    .iter()
                    .any(|p| p[3] != 0)
            );
        }
        assert_eq!(seen, [false, true, true, true]);
    }

    #[test]
    fn falling_hazard_explodes_at_impact_and_repeats_without_dying() {
        let mut level = Level::load(LevelId::Second).unwrap();
        let hazard = &mut level.screens[7].enemies[0];
        let mut impacts = Vec::new();
        for tick in 1..=122 {
            if hazard.update(ScreenKills(0)) == Some(ScriptEvent::Explode) {
                impacts.push((tick, hazard.x, hazard.y));
            }
        }
        assert_eq!(impacts, [(61, 20, 176), (122, 20, 176)]);
        assert!(!hazard.dead);
    }
}
