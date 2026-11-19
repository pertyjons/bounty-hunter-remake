use crate::types::{MusicStartPos, ScreenKills};
use serde::Deserialize;

/// Enemy type determines behavior when colliding with the player.
/// From mission.i enemy type constants.
#[derive(Debug, Clone, Copy, PartialEq, Eq, Deserialize)]
pub(crate) enum EnemyType {
    Enemy,
    Hurt,
    FollowX,
    FollowY,
    Ride,
    Exit,
    Jump,
    Coin,
    Health,
    Shield,
    Firepower,
    ThiefMoney,
    ThiefPoints,
    ThiefWeapon,
    Dummy,
    RideAndFollow,
}

/// AI movement command for scripted enemy behavior.
/// From mission.i EN_* constants (MissionAD40+.asm).
#[derive(Debug, Clone, Deserialize)]
#[allow(dead_code)]
pub(crate) enum MoveCommand {
    Seek(i16, i16),
    SetSpeed(i16, i16),
    Move(i16, i16),
    Anim(u16, u16),
    AnimSpeed(u16, u16),
    Wait(u16, u16),
    Explode,
    WaitKills(u16, u16),
    Kill,
    SetMusicPos(u16, u16),
    Jump(usize, usize),
    End(u16, u16),
}

/// Enemy instance data as loaded from RON.
#[derive(Debug, Clone, Deserialize)]
pub(crate) struct EnemyDef {
    pub(crate) sprite: String,
    #[allow(dead_code)]
    pub(crate) enemy_type: EnemyType,
    #[allow(dead_code)]
    pub(crate) type_data: i16,
    #[allow(dead_code)]
    pub(crate) width_words: u16,
    pub(crate) height: u16,
    pub(crate) x: i16,
    pub(crate) y: i16,
    pub(crate) x_speed: i16,
    pub(crate) y_speed: i16,
    #[allow(dead_code)]
    pub(crate) hits: u16,
    pub(crate) start_frame: u16,
    pub(crate) frame_count: u16,
    pub(crate) anim_speed: u16,
    /// Initial animation frame offset (CurrFrame in original).
    /// Used to phase-offset identical sprites (e.g., fans at different phases).
    #[serde(default)]
    pub(crate) initial_frame: u16,
    pub(crate) move_table: Vec<MoveCommand>,
}

/// Runtime enemy state.
pub(crate) struct Enemy {
    pub(crate) def: EnemyDef,
    pub(crate) x: i32,
    pub(crate) y: i32,
    /// Horizontal movement speed (set by SetSpeed or from def).
    pub(crate) x_speed: i32,
    /// Vertical movement speed.
    pub(crate) y_speed: i32,
    /// Animation: first frame of current animation range.
    pub(crate) start_frame: u16,
    /// Animation: number of frames in current range.
    pub(crate) frame_count: u16,
    /// Animation: current frame offset within range (0..frame_count).
    pub(crate) curr_frame: u16,
    /// Animation: speed setting (frames between advances).
    pub(crate) anim_speed: u16,
    /// Animation: counter that increments each frame.
    pub(crate) speed_counter: u16,
    /// AI: current index into move_table.
    pub(crate) table_index: usize,
    /// AI: wait counter for Wait commands.
    pub(crate) wait_counter: u16,
    /// Whether this enemy has been killed/collected.
    pub(crate) dead: bool,
}

#[derive(Debug, PartialEq, Eq)]
pub(crate) enum ScriptEvent {
    StopMusic,
    PlayMusic(MusicStartPos),
    Explode,
}

impl Enemy {
    pub(crate) fn from_def(def: EnemyDef) -> Self {
        Self {
            x: def.x as i32,
            y: def.y as i32,
            x_speed: def.x_speed as i32,
            y_speed: def.y_speed as i32,
            start_frame: def.start_frame,
            frame_count: def.frame_count,
            curr_frame: def.initial_frame,
            anim_speed: def.anim_speed,
            speed_counter: 0,
            table_index: 0,
            wait_counter: 0,
            dead: false,
            def,
        }
    }

    /// Called only for a projectile hit on a live, shootable enemy.
    pub(crate) fn hit_by_shot(&mut self, kills: &mut ScreenKills) -> bool {
        self.def.hits = self.def.hits.wrapping_sub(1);
        if self.def.hits != 0 {
            return false;
        }
        self.dead = true;
        kills.0 += 1;
        true
    }

    /// Absolute frame index for rendering (start_frame + curr_frame).
    pub(crate) fn render_frame(&self) -> u16 {
        self.start_frame + self.curr_frame
    }

    /// Execute one frame of AI commands and animation.
    /// Matches MoveEnemies → TestTags → BlitEnemies sequence in original.
    pub(crate) fn update(&mut self, kills: ScreenKills) -> Option<ScriptEvent> {
        if self.dead {
            return None;
        }
        let event = self.execute_command(kills);
        self.advance_animation();
        event
    }

    /// Execute the current AI command (TestTags, ASM line 1294).
    /// Only Move and Jump chain into another command on the same tick.
    fn execute_command(&mut self, kills: ScreenKills) -> Option<ScriptEvent> {
        // Guard: no move table or past end
        if self.def.move_table.is_empty() {
            return None;
        }

        // Allow chaining non-blocking commands (limit iterations to prevent infinite loops)
        for _ in 0..20 {
            if self.table_index >= self.def.move_table.len() {
                return None;
            }

            match &self.def.move_table[self.table_index] {
                MoveCommand::Seek(target_x, target_y) => {
                    let tx = *target_x as i32;
                    let ty = *target_y as i32;

                    let reached = self.x == tx && self.y == ty;
                    // The ASM compares the pre-move position before advancing.
                    if self.x < tx {
                        self.x = (self.x + self.x_speed).min(tx);
                    } else if self.x > tx {
                        self.x = (self.x - self.x_speed).max(tx);
                    }
                    if self.y < ty {
                        self.y = (self.y + self.y_speed).min(ty);
                    } else if self.y > ty {
                        self.y = (self.y - self.y_speed).max(ty);
                    }

                    // Advance when target reached
                    if reached {
                        self.table_index += 1;
                    }
                    return None; // Seek blocks (one move per frame)
                }

                MoveCommand::Wait(frames, _) => {
                    if self.wait_counter == 0 {
                        // Initialize counter on first frame
                        self.wait_counter = *frames;
                    }
                    self.wait_counter = self.wait_counter.wrapping_sub(1);
                    if self.wait_counter == 0 {
                        self.table_index += 1;
                    }
                    return None;
                }

                MoveCommand::Anim(start, count) => {
                    // Set animation range, reset counters
                    self.start_frame = *start;
                    self.frame_count = *count;
                    self.curr_frame = 0;
                    self.speed_counter = 0;
                    self.table_index += 1;
                    return None;
                }

                MoveCommand::AnimSpeed(speed, frame) => {
                    self.anim_speed = *speed;
                    self.curr_frame = *frame;
                    self.table_index += 1;
                    return None;
                }

                MoveCommand::Move(x, y) => {
                    // Teleport to position (non-blocking)
                    self.x = *x as i32;
                    self.y = *y as i32;
                    self.table_index += 1;
                }

                MoveCommand::SetSpeed(xs, ys) => {
                    self.x_speed = *xs as i32;
                    self.y_speed = *ys as i32;
                    self.table_index += 1;
                    return None;
                }

                MoveCommand::Jump(target, _) => {
                    // Jump to command index and re-execute immediately
                    self.table_index = *target;
                    // Loop continues — will execute command at new index
                }

                MoveCommand::Kill => {
                    self.dead = true;
                    return None;
                }

                MoveCommand::End(_, _) => {
                    // Stop processing
                    return None;
                }

                MoveCommand::WaitKills(required, _) => {
                    if kills.0 == *required {
                        self.table_index += 1;
                    }
                    return None;
                }
                MoveCommand::Explode => {
                    self.table_index += 1;
                    return Some(ScriptEvent::Explode);
                }
                MoveCommand::SetMusicPos(command, position) => {
                    let event = match command {
                        1 => ScriptEvent::StopMusic,
                        2 => ScriptEvent::PlayMusic(MusicStartPos(*position)),
                        _ => return None,
                    };
                    self.table_index += 1;
                    return Some(event);
                }
            }
        }
        None
    }

    /// Advance animation frame based on speed counter.
    /// Matches BlitEnemies animation logic (ASM line 1494).
    fn advance_animation(&mut self) {
        if self.frame_count == 0 {
            return;
        }

        self.speed_counter += 1;
        if self.speed_counter > self.anim_speed {
            self.speed_counter = 0;
            self.curr_frame += 1;
            if self.curr_frame >= self.frame_count {
                self.curr_frame = 0;
            }
        }
    }
}

/// Screen-level enemy data as deserialized from screens.ron.
#[derive(Debug, Deserialize)]
pub(crate) struct ScreenEnemyData {
    pub(crate) enemies: Vec<EnemyDef>,
}

/// All enemy data for a level, keyed by screen number (1-based).
#[derive(Debug, Deserialize)]
pub(crate) struct LevelEnemyData {
    pub(crate) screens: std::collections::HashMap<u32, ScreenEnemyData>,
}

/// Load enemy data for all screens from the screens.ron file.
pub(crate) fn load_enemy_data(path: &str) -> Result<LevelEnemyData, String> {
    let contents = crate::assets::text(path).ok_or_else(|| format!("Failed to read {path}"))?;
    ron::from_str(contents).map_err(|e| format!("Failed to parse {path}: {e}"))
}
