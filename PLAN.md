# Bounty Hunter Remake -- Conversion Plan Amiga 68K ASM -> Rust

## Context

**Bounty Hunter** (1995-96) by Per Jonsson and Buster Blom is a 2D platformer for Amiga 500, written in 68000
assembly. The game uses the Amiga's custom hardware (Blitter, Copper, hardware sprites, Paula sound). The goal is a
faithful recreation in Rust running on Windows, Linux, and macOS.

**The game in brief:** Side-scrolling platformer with discrete screen transitions (320x200, 8 colors). The player
walks, jumps, ducks, and shoots. 16 enemy types with a scripted AI system. 2 levels. MOD music (4 channels), 8 sound
effects. Intro/outro sequences.

---

## Technology Choices

| Area                 | Choice                                              | Rationale                                                                              |
|----------------------|-----------------------------------------------------|----------------------------------------------------------------------------------------|
| **Framework**        | `macroquad`                                         | Simple 2D API, cross-platform without configuration, suits the game's procedural loop  |
| **Audio**            | `cpal` + `mod_player` + `crossbeam-channel`         | Pure-Rust MOD playback (honors Bxx/Dxx loops), dedicated mixer on a cpal output stream |
| **Resolution**       | 320x200 -> RenderTarget, nearest-neighbor upscaling | Preserves pixel art exactly                                                            |
| **Data format**      | RON (Rusty Object Notation)                         | For level data, enemy instances, configuration                                         |
| **Asset conversion** | Separate tool in workspace                          | IFF/bitplane -> PNG, raw PCM -> WAV, binary maps -> RON                                |

---

## Phase 0: Project Structure and Asset Conversion

**Goal:** Create workspace, build conversion tools, convert all assets.

### Project Structure

```
bounty-hunter/
  Cargo.toml                    # workspace
  asset-converter/              # one-time tool
    src/
      main.rs                   # conversion tool
      iff.rs                    # IFF/ILBM parser
      bitplane.rs               # raw bitplane data -> RGBA
      sprite.rs                 # Amiga sprite data -> PNG
      map.rs                    # binary map conversion
      sfx.rs                    # raw PCM -> WAV
  game-data/                    # shared data structures
    src/
      lib.rs
      level.rs                  # LevelData, ScreenData, EnemyInstance
      enemy_types.rs            # EnemyType enum
      commands.rs               # MoveCommand enum
  bounty-hunter/                # the game
    src/
      main.rs                   # entry point, window, main loop
      game.rs                   # Game struct, state machine
      renderer.rs               # 320x200 render target, tilemap rendering
      player.rs                 # player movement, animation, state
      enemy.rs                  # enemy logic, AI, animation
      collision.rs              # mask generation, mark/wall tests
      combat.rs                 # shooting, hit detection
      effects.rs                # explosions
      audio.rs                  # music + SFX
      hud.rs                    # score, lives, firepower bar
      input.rs                  # keyboard/gamepad abstraction
      intro.rs                  # intro sequence
      outro.rs                  # outro sequence
      states.rs                 # game state enum
    assets/
      music/                    # mod.intromus, mod.level1, etc.
      sfx/                      # converted WAV files
      sprites/                  # converted PNG sprite sheets
      levels/
        level1/
          tileset.png           # converted background tiles
          screens.ron            # all screen and enemy data
          maps/                 # converted tile maps
        level2/
          ...
      ui/
        scoreboard.png
        font.png
        intro_logo.png
        ...
```

### Asset Conversion

| Source format         | Target format    | Details                                                 |
|-----------------------|------------------|---------------------------------------------------------|
| IFF/ILBM (.iff)       | PNG              | Palette + bitplane data, standard format                |
| Raw bitplane (.r)     | PNG              | Known width/height from ASM code, interleaved bitplanes |
| Amiga sprites (.data) | PNG sprite sheet | 16 frames, 21px tall, attached sprite pairs             |
| Raw 8-bit PCM (sfx/)  | WAV              | Sample rate = 3546895 / period (PAL clock)              |
| Binary maps (.dat)    | RON/JSON         | Skip 20-byte header, 1000 big-endian u16                |
| MOD files (mod.*)     | MOD (unchanged)  | mod.intromus, mod.level1, mod.level2, mod.outro         |
| Level data (.asm)     | RON              | Manual transcription of enemy instances and screen data |

---

## Phase 1: Window, Rendering, and Background

**Goal:** Display a static background screen with HUD.

### Tasks

- Create 320x200 off-screen RenderTarget, upscaled to window with nearest-neighbor
- Load tileset PNG (1280 tiles of 8x8 pixels, 3 bitplanes in original)
- Render a screen from map data (40 columns x 25 rows)
- Per-screen palette (from copper list in original: 8 background + 8 enemy colors)
- HUD at the bottom (320x18px):
    - Score display (8 digits)
    - Lives (hearts, max 6)
    - Firepower bar (0-126, gradient)
    - Point-o-meter (countdown timer)

### Reference Code

The original's `PrintScreen` (line ~1782 in MissionAD40+.asm): iterates 25 rows x 40 columns, indexes into tileset
with `mulu #24,d0` (24 bytes per 8x8x3bpp tile).

**Key files to create:** `renderer.rs`, `level.rs`, `hud.rs`

---

## Phase 2: Player Character

**Goal:** Movable character with background collision.

### Movement

- **Walking:** 1 pixel/frame, 16-frame animation per direction
- **Jumping:** Parabola table with 12 steps: `[0, -4, -4, -3, -3, -2, -2, -2, -1, -1, -1, -1]`
- **Falling:** Gravity table with 12 steps: `[0, 1, 1, 1, 1, 2, 2, 2, 3, 3, 4, 4]`, then +4/frame constant
- **Ducking:** 9px tall sprite instead of 21px, Y offset +11

### Collision System

- **MarkMask** (walkable ground): `bitplane0 AND NOT(bitplane1 OR bitplane2)` = color 1 only (white)
    - $FF byte check: all 8 pixels in a byte must be mark, otherwise cleared to $00
    - Only first scanline of each tile row (every 8 pixels vertically) is processed
    - Mark rows in buffer spaced 512 bytes apart (64×8)
- **WallMask** (solid obstacles): `bitplane0 OR bitplane1 OR bitplane2` = any non-background pixel
    - All 200 scanlines processed, no byte check
- TestMark checks 4 rows below feet_y (= spr_YPos + spr_Hight):
    - Row 1 hit → on ground (Fall=0), sets respawn position
    - Row 2 hit → Fall=1 (table[1]=1px drop next frame)
    - Row 3 hit → Fall=5 (table[5]=2px drop next frame)
    - Row 4 hit → Fall=8 (table[8]=3px drop next frame)
    - Fall values are indices into FallTable; table values give exactly the pixels needed to reach tile boundary
- TestWalls checks at feet_y - 1 (one pixel above feet), uses WallMask
- **Conveyor belts:** tile index 1240 = left, 1241 = right -> +/-2 px/frame

### Input

- Keyboard: arrow keys for movement, space/ctrl for firing, ESC to quit
- Gamepad: left stick/D-pad + button A/B

**Key files to create:** `player.rs`, `collision.rs`, `input.rs`

---

## Phase 3: Screen Transitions

**Goal:** Navigate between screens in the level's grid system.

### Screen Transition Rules

| Condition | Action                                   |
|-----------|------------------------------------------|
| X >= 314  | Go right (screen_index += 1), set X = 0  |
| X <= -10  | Go left (screen_index -= 1), set X = 304 |
| Y <= -21  | Go up (screen_index -= level.x_size)     |
| Y >= 179  | Go down (screen_index += level.x_size)   |

- Level 1: 3x3 grid system (9 screens)
- Level 2: 12x2 grid system (24 slots, some null)
- On transition: load new tilemap, palette, regenerate collision masks, reset explosion/fire state

**Key files to update:** `level.rs`, `player.rs`

---

## Phase 4: Enemies and AI

**Goal:** All 16 enemy types with scripted movement system.

### AI Command System

Each enemy has a list of commands executed sequentially:

```rust
enum MoveCommand {
    Seek { x: i16, y: i16 },             // Move toward target at given speed
    SetSpeed { x_speed: i16, y_speed: i16 },
    Move { x: i16, y: i16 },             // Teleport to position
    Anim { start_frame: u16, count: u16 }, // Set animation interval
    AnimSpeed { speed: u16, count: u16 },
    Wait { frames: u16 },                // Pause N frames
    Explode,                             // Trigger explosion at enemy position
    WaitKills { count: u16 },            // Block until N enemies killed on screen
    Kill,                                // Mark enemy as dead
    SetMusicPos { cmd: u16, val: u16 },  // Music control (1=stop, 2=start+position)
    Jump { target: usize },              // Jump to another command (for loops)
    End,                                 // Stop
}
```

### Enemy Types

| Nr    | Type          | Description                             |
|-------|---------------|-----------------------------------------|
| 1     | Enemy         | Standard shootable enemy, 4 HP          |
| 2     | Hurt          | Invulnerable hazard, damages player     |
| 3     | FollowX       | Platform that moves player horizontally |
| 4     | FollowY       | Platform that moves player vertically   |
| 5     | Ride          | Rideable platform (player stands on)    |
| 6     | Exit          | Triggers level transition               |
| 7     | Jump          | Forces the player to jump               |
| 8     | Coin          | Collectible, gives TypeData points      |
| 9     | Health        | Gives TypeData extra lives              |
| 10    | Shield        | Collectible (damage reduction)          |
| 11    | Firepower     | Collectible (weapon upgrade)            |
| 12-14 | Thieves       | Steal money/points/weapons              |
| 15    | Dummy         | No effect                               |
| 16    | RideAndFollow | Rideable + moves player horizontally    |

### Enemy Structure

```rust
struct Enemy {
    sprite_id: String,
    enemy_type: EnemyType,
    type_data: i8,
    flags: EnemyFlags,          // Dead, Hit, etc.
    direction: Direction,
    width: u16,
    height: u16,
    x: i16,
    y: i16,
    x_speed: i16,
    y_speed: i16,
    hits: u16,
    points: u16,
    // Animation
    start_frame: u16,
    curr_frame: u16,
    frame_count: u16,
    anim_speed: u16,
    anim_counter: u16,
    // AI
    move_table: Vec<MoveCommand>,
    table_counter: usize,
}
```

**Key files to create:** `enemy.rs`

---

## Phase 5: Combat and Collision

**Goal:** Shooting, hit detection, explosions, death, respawn.

### Firing

- Firepower: -2/frame when firing, +1/frame regeneration, max 126
- Two weapon ranges: short (8 steps x 4px = 32px) and long (16 steps x 4px = 64px)
- Fire animation: 3 frames, speed 2
- Relative position: X+4, Y+7 from player (adjusted for ducking)

### Collision Types

| Collision       | Method                      | Result                               |
|-----------------|-----------------------------|--------------------------------------|
| Fire vs enemy   | AABB                        | Reduce HP, hit flash, wall explosion |
| Fire vs wall    | Fire vs WallMask            | Wall explosion                       |
| Player vs enemy | AABB (adjusted for ducking) | Type-specific handling               |

### Death and Respawn

- -1 life, explosion at player position
- 120 frames of invulnerability (flashing sprite)
- Respawn at StartXPos/StartYPos
- 0 lives -> Game Over

### Explosions

- **Large explosion:** 15 frames, 38px tall (on enemy/player death)
- **Wall explosion:** 9 frames, 10px tall, drifts down 1px/frame (on fire hit)

**Key files to create:** `combat.rs`, `effects.rs`

---

## Phase 6: Audio (IMPLEMENTED — see `PLAN_AUDIO.md` and `PROGRESS.md` Phase 9)

**Status:** complete for level 1. Details of the final architecture live in
`PLAN_AUDIO.md`; this section is kept for context.

### Architecture summary

- `src/audio.rs` — cpal output stream on a dedicated `bh-audio` thread; game
  thread sends commands over `crossbeam-channel::bounded(64)`.
- `mod_player` decodes the four MOD files (`assets/audio/music/*.mod`) and
  honours the Bxx/Dxx position-jump effects used for loops in level1/level2/intromus.
- SFX are 8 raw 8-bit signed PCM samples in `assets/audio/sfx/*.raw`; metadata
  (period/volume/wait_frames) lives in `assets/audio/sfx.ron`.
- Up to 4 simultaneous SFX voices (`ArrayVec`), linearly interpolated, mixed
  with the music stream into stereo f32 output.

### Music files

| File           | `MusicId`  | Usage                                       |
|----------------|------------|---------------------------------------------|
| `intromus.mod` | `Intromus` | Intro/credits + game over (from pattern 44) |
| `level1.mod`   | `Level1`   | Level 1 gameplay (loops on pattern 34)      |
| `level2.mod`   | `Level2`   | Level 2 gameplay (loops on pattern 32)      |
| `outro.mod`    | `Outro`    | Outro/ending                                |

### Sound effects

| `SfxId`      | Length (bytes) | Period | Volume | Rate      | Trigger                   |
|--------------|----------------|--------|--------|-----------|---------------------------|
| `DieEnemy`   | 7400           | 503    | 44     | ~7052 Hz  | Enemy dies                |
| `BountyDie`  | 14588          | 500    | 44     | ~7094 Hz  | Player dies               |
| `GetCoin`    | 5118           | 200    | 30     | ~17734 Hz | Pick up coin              |
| `GetHealth`  | 7070           | 200    | 30     | ~17734 Hz | Pick up health            |
| `EnemyShoot` | 1542           | 311    | 20     | ~11404 Hz | Fire weapon (player shot) |
| `Step`       | 600            | 634    | 30     | ~5594 Hz  | Footstep (every 8 frames) |
| `Jump`       | 4194           | 317    | 20     | ~11193 Hz | Jump                      |
| `WallShoot`  | 4960           | 224    | 20     | ~15835 Hz | Fire hits wall / enemy    |

- Per-SFX cooldown (`wait_frames`) gates retriggering, matching ASM `sound_Wait`.
- Music position can be set via `MusicStartPos` (Amiga parity — used for the
  game-over jingle at position 44 of intromus).
- Debug keys: `F4` mute music, `F5` mute SFX.

**Files:** `src/audio.rs`, `src/types.rs` (audio newtypes), triggers in
`player.rs`, `combat.rs`, `effects.rs`, `main.rs`.

---

## Phase 7: Game States -- Intro, Outro, Game Over

**Goal:** Complete game flow.

### Intro Sequence

1. **Producer credits:** Two images displayed with fade-up/fade-down color cycling (6 seconds each)
2. **Title screen:** Alternates between logo, "MiniCase" and "IntroPicture" with timed transitions
3. **Scrolling text:** Bitmap font from `pics/newfont.r`, variable width
    - Special characters: `\` = set X, `|` = set Y, `1` = new line, `w` = wait, `c` = clear (dissolve), `r` = reset
4. Press fire to start the game

### Game Over

- Stop music, play intro music from pattern 44
- Display "GAME OVER" text
- Wait for fire button press
- Go to outro -> intro loop

### Outro

- Outro image with outro music
- Scrolling outro text
- Press fire to return to intro

**Key files to create:** `states.rs`, `intro.rs`, `outro.rs`

---

## Phase 8: Level 2 and Polish

- Transcribe all 24 screens from Level1.2.asm to RON
- Level 2 has a different tileset (background2.iff) and enemy sprites
- Level transition via Exit enemy type -> load next level from LevelList
- Time bonus: remaining time added to score on level clear
- Lock framerate to 50 FPS (faithful PAL timing) with fixed timestep accumulator
- Support for both keyboard and gamepad

---

## Phase 9: Cross-platform and Distribution

- GitHub Actions CI for Windows, Linux, macOS
- macroquad handles platform abstraction
- Bundle assets with binary (or `include_bytes!` for single-file distribution)
- Test gamepad on each platform (macroquad uses gilrs)
- Window icon, title, fullscreen toggle (F11)
- Possibly: save states, volume control, resolution options

---

## Dependencies

```toml
[dependencies]
macroquad = "0.4"            # windowing, rendering, input
serde = { version = "1", features = ["derive"] }
ron = "0.12"                 # level / SFX metadata
cpal = "0.17"                # audio output stream
mod_player = "0.1"           # MOD decoder (honors Bxx/Dxx loops)
crossbeam-channel = "0.5"    # game → audio thread command channel
arrayvec = "0.7"             # bounded SFX voice pool
```

---

## Risks and Mitigations

| Risk                      | Mitigation                                                                                       |
|---------------------------|--------------------------------------------------------------------------------------------------|
| MOD playback precision    | `mod_player` implements Bxx/Dxx; verified against in-song loops in level1/level2/intromus        |
| Level 2 may be incomplete | Few assets in level2 folder; may need to ship with level 1 only                                  |
| Collision precision       | Mask calculation must replicate the original's bitplane logic exactly                            |
| Timing                    | Fixed timestep accumulator to match PAL 50Hz regardless of display refresh rate                  |
| Asset conversion          | Amiga bitplane format is well-known but interleave stride and endianness require careful testing |

---

## Critical Reference Files in Original/

| File                   | Contents                                                                                  |
|------------------------|-------------------------------------------------------------------------------------------| 
| `MissionAD40+.asm`     | Complete game engine: main loop, all game logic, rendering, collision, audio, intro/outro |
| `mission.i`            | All struct definitions, constants, enemy types, flags, AI commands                        |
| `Level1.1.asm`         | Level 1: 9 screens, all enemy instances with AI tables, palettes, map references          |
| `Level1.2.asm`         | Level 2: 24 screens with enemy data                                                       |
| `Player61.i`           | P61A music player include                                                                 | 
| `level1/background1.r` | Background tileset (1280 tiles, 8x8, 3 bitplanes)                                         |
