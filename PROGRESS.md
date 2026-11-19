# Bounty Hunter Remake -- Conversion Log

Documentation of how the conversion of Bounty Hunter (Amiga 68K ASM) to Rust has been carried out, step by step.

---

## Version 0.6.0

- Added the second level from the original Amiga data. The first level's exit now leads to 13 more rooms, including the bonus room above room 2.5.
- Restored projectile kill counts for boss doors and corrected boss limb animation, suspended diggers, electric beams and conveyor movement. The missile launcher passes behind its shelter when it reloads.
- F1 and F2 place the player at room entrances. F6 toggles invincibility and displays its status below the HUD.
- Space or Enter skips the opening credits. A separate press of Space, Enter or Ctrl starts the game from the title screen.
- Updated Rust dependencies and raised the minimum supported Rust version to 1.100.0.

## Phase 0: Asset Conversion (2026-04-09)

### Graphics: IFF/ILBM to PNG

**Tool:** ImageMagick 7.1.1 + netpbm-progs (ilbmtoppm delegate)

All 99 .iff files in the Original/ directory were converted to PNG:

```bash
magick <file>.iff -transparent "rgb(0,0,0)" assets/<dir>/<file>.png
```

- Black (palette index 0) set as transparent via `-transparent "rgb(0,0,0)"`
- Result: `assets/level1/` (57), `assets/level2/` (3), `assets/pics/` (26), `assets/misc/` (13)

#### Format Verification: IFF vs .r and .mask

Before conversion, we verified our understanding of the Amiga formats by extracting raw bitplane data from the .iff
files and comparing with the existing .r and .mask files:

- **.r files** = interleaved bitplane data with extra "blitword" (2 bytes/row) for the Amiga blitter
    - BOB sprites: `row_bytes = (ceil(w/16) + 1) * 2` (with blitword)
    - Backgrounds/large images: `row_bytes = ceil(w/16) * 2` (without blitword)
- **.mask files** = OR of all bitplanes (opaque pixel = 1), duplicated per plane, same layout as .r
- 48/57 .r files and 49/55 .mask files matched perfectly
- Deviations: Spaceman (12 bytes of manual pixel edits), background1/ElectroDown/bosstent/ByggGubb4 (separately
  maintained data)

**Conclusion:** The .iff files are the correct source graphics. The .r/.mask files are not needed for the remake.

### Tile Maps: GRIME Format to RON

**Tool:** Python script (struct module)

9 map files (`map1.1`–`map1.9`) were converted to RON:

- **GRIME format:** 5 bytes magic "GRIME" + metadata + 20 bytes header total
- **Map data:** 40x25 tiles, each tile index = 2 bytes big-endian u16
- **Tile index:** Direct number (0–1241), multiplied by 24 in the original for byte offset in tileset
- Result: `assets/levels/level1/maps/screen1.ron` – `screen9.ron`

### Palettes: Assembly Code to RON

**Source:** Level1.1.asm (`.ScreenColors` block per screen)

- 9 screens with 16 colors each (8 background + 8 enemy)
- Amiga OCS 12-bit format ($0RGB) converted to 24-bit RGB
- Background colors are identical for all screens; enemy colors vary
- Result: `assets/levels/level1/palettes.ron`

### Enemy Data and AI Tables: Assembly Code to RON

**Source:** Level1.1.asm (enemy structures and movetables)

Python parser that extracts:

- 114 enemy instances distributed across 9 screens
- 34 AI movetables with commands (Seek, Wait, Anim, Jump, Move, Explode, etc.)
- Per enemy: sprite, type, position, speed, HP, animation data, move_table

AI commands (from mission.i):

| Command      | Value | Description                 |
|--------------|-------|-----------------------------|
| EN_SEEK      | -1    | Move toward position        |
| EN_MVSPEED   | -2    | Set speed directly          |
| EN_MOVE      | -3    | Teleport to position        |
| EN_ANIM      | -4    | Set animation interval      |
| EN_ANSPEED   | -5    | Set animation speed         |
| EN_WAIT      | -6    | Pause N frames              |
| EN_EXPLODE   | -8    | Trigger explosion           |
| EN_WAITKILLS | -9    | Wait until N enemies killed |
| EN_KILL      | -10   | Mark enemy as dead          |
| EN_SETMUSPOS | -11   | Control music position      |
| EN_JUMP      | -29   | Jump to command (loop)      |
| EN_END       | -30   | Stop                        |

Result: `assets/levels/level1/screens.ron`

### Player Sprites: Amiga Hardware Sprite Data to PNG

**Source:** `pics/RoboSprites.data` (16 KB), `pics/RobotDuck.left2.data`, `pics/RobotDuck.right2.data`

**Tool:** Python (PIL/Pillow)

Amiga hardware sprite format:

- **Attached sprite pair** (sprite 0 + sprite 1): 4 bitplanes = 16 colors
- Each frame: 256 bytes (128 per sprite half)
- Per half: 4 bytes control word + 21 scanlines x 4 bytes (2 words) + padding
- 16 pixels wide, 21 pixels tall
- 4 sections x 16 frames: walk_left, walk_right, fire_left, fire_right

Sprite palette (COLOR16–COLOR31 from copper list):

| Index | Color              | Usage       |
|-------|--------------------|-------------| 
| 0     | Transparent        |             |
| 1     | $0ccf (light blue) | Player body |
| 2     | $088e (mid blue)   | Player body |
| 3     | $0554 (dark brown) | Player body |
| 9     | $0fff (white)      | Details     |
| 13    | $0aaa (light gray) | Outlines    |
| 14    | $0777 (gray)       | Outlines    |
| 15    | $0333 (dark gray)  | Outlines    |

Result:

- `assets/sprites/player_walk_left.png` (256x21, 16 frames)
- `assets/sprites/player_walk_right.png` (256x21, 16 frames)
- `assets/sprites/player_fire_left.png` (256x21, 16 frames)
- `assets/sprites/player_fire_right.png` (256x21, 16 frames)
- `assets/sprites/duck_left.png` (16x9)
- `assets/sprites/duck_right.png` (16x9)

### Explosion Sprites

**Source:** `pics/explosion.data` (4.7 KB), `pics/Wallexp.data` (432 bytes)

- **Large explosion:** 15 frames, 16x38 pixels, palette COLOR24-27 ($0000, $0fff, $0ff0, $0f00)
- **Wall explosion:** 9 frames, 16x10 pixels, same palette type

Result:

- `assets/sprites/explosion.png` (240x38)
- `assets/sprites/wall_explosion.png` (144x10)

### Not Yet Converted (Planned)

- **Level 2** — Level1.2.asm + level 2 maps (same process as level 1)
- **MOD music** — Kept in original format, handled via Pertylizer library (saved for last)
- **Sound effects** — Raw PCM in Original/, converted when Pertylizer library is ready
- **Game Over sprite** — 4-sprite composite in `pics/gamover.data` (448 bytes)

---

## File Structure After Phase 0

```
assets/
├── level1/              # 57 enemy/object sprites (PNG from IFF)
├── level2/              # 3 sprites (PNG from IFF)
├── levels/
│   └── level1/
│       ├── maps/        # screen1.ron – screen9.ron (tile maps)
│       ├── palettes.ron # 9 screen palettes (RGB)
│       └── screens.ron  # 114 enemies + 34 AI tables
├── misc/                # 13 miscellaneous sprites
├── pics/                # 26 UI images (logo, intro, outro, font, scoreboard)
└── sprites/             # Player character + explosions
    ├── player_walk_left.png
    ├── player_walk_right.png
    ├── player_fire_left.png
    ├── player_fire_right.png
    ├── duck_left.png
    ├── duck_right.png
    ├── explosion.png
    └── wall_explosion.png
```

---

## Phase 1: Window, Rendering, and Background (2026-04-09)

### Rust Project

**Framework:** macroquad 0.4, serde + ron 0.12

- Cargo project with `src/main.rs`, `types.rs`, `level.rs`, `renderer.rs`, `hud.rs`
- Newtype pattern per CLAUDE.md: `TileIndex` with `#[serde(transparent)]` for seamless RON deserialization
- All constants (GAME_WIDTH, TILE_SIZE, MAP_COLS, etc.) collected in `types.rs`

### Rendering

- 320x256 `RenderTarget` (200px play area + 1px gap + 18px HUD + spare rows below, matching full-height default)
- Nearest-neighbor upscaling to window (3x default, integer scale)
- Tileset: `background1.png` (320x256 = 40x32 tiles = 1280 tiles)
- Tile rendering: 40x25 grid per screen, tile index -> position in tileset via `TileIndex::tileset_col()`/
  `tileset_row()`

### HUD

- Background: `Scoreboard.png` converted with copper palette (not IFF palette)
- Digit font: `points.png` converted with correct color mapping (green + dark green + gray)
    - The font is written to bitplane 1+2 in the original, the scoreboard has bitplane 0 set -> gives green (color 3)
- Firepower bar: blue->red gradient with 5 scanlines (copper gradient from assembly)
- Hearts for lives from digit font char index 10

**HUD copper palette** (16 colors, decoded from MissionAD40+.asm line 2962-2971):

| Index | Color  | Usage                                  |
|-------|--------|----------------------------------------|
| 3     | $00f0  | Digits (green)                         |
| 4     | $066f  | "BOUNTYHUNTER" (blue)                  |
| 5     | $0070  | Digit shadow (dark green)              |
| 9     | $0f00  | Labels (red)                           |
| 12    | varies | Firebar (copper gradient per scanline) |

### Screen Navigation

- All 9 screens loaded at startup
- F1/F2 switches between screens (debug feature)
- All 9 tile maps verified visually

---

## Phase 2: Player Character and Collision (2026-04-10)

### Player Movement

- Player struct with integer positions (`i32`) — no fractional pixels, matching original's word-sized coordinates
- Walking: 1 px/frame, 16-frame animation per direction
- Jumping: parabola table with 12 entries, applied unconditionally (no ceiling check, matching original)
- Falling: gravity table with 12 entries, then terminal velocity +4 px/frame
- Ducking: 9px collision height, sprite drawn at player.y (no Y offset)

### Collision System — Faithful to Original ASM

Thorough analysis of `MissionAD40+.asm` revealed several differences from the initial PLAN.md assumptions:

**Mark mask (ground detection):**

- Correct formula: `bp0 AND NOT(bp1 OR bp2)` = palette color 1 (white) only
    - PLAN.md originally had wrong formula `bp1 AND NOT(bp2 OR bp3)`
- $FF byte check: all 8 pixels in a tile row must be mark, otherwise entire byte cleared
- Only first scanline (row 0) of each tile processed — ground detection at tile-row granularity (every 8 pixels
  vertically)
- Generated at runtime from tileset PNG (no pre-generated collision.bin)
- Background color (black, palette index 0) treated as non-collision regardless of PNG alpha

**Wall mask:**

- Formula: `bp0 OR bp1 OR bp2` = any non-background pixel
- All 8 rows per tile, per-pixel resolution

**TestMark (ground check, ASM lines 443-532):**

- Checks 4 rows below `feet_y` (= spr_YPos + spr_Hight)
- Uses FeetMask (actual sprite foot pixel pattern) for horizontal test points
- Row 0 hit → on ground (Fall=0), row 1 → Fall=1, row 2 → Fall=5, row 3 → Fall=8
- Fall values are indices into FallTable; table values give exactly the pixels needed to reach next tile boundary

**TestWalls (horizontal wall check, ASM lines 534-578):**

- Checks ONLY at `feet_y - 1` (one row) — no body or head collision
- Uses same FeetMask as TestMark — only tests where sprite has actual foot pixels
- No ceiling check exists — jumps apply Y movement unconditionally (TestJumpFall, line 869)

**Frame execution order (ASM lines 171-188):**

1. GetJoystick — read input, set spr_XAdd (±1)
2. TestMark — check ground, set Fall
3. TestWalls — check horizontal walls at feet, clear XAdd if blocked
4. TestJumpFall — apply Y movement (jump table or fall table)
5. MoveGubbe — apply spr_XAdd to spr_XPos, render sprite

### FeetMask System

Per-frame feet masks computed from sprite pixel data at load time, matching original's `fixfeetmask` routine (ASM line
1899):

- OR of bottom 4 scanline rows per animation frame
- 16 masks per direction (FeetMaskLeft[16], FeetMaskRight[16])
- Mask shifts with walking animation — feet "slide" forward during walk cycle
- Right frame 0: pixels 4-8 (5px wide), frame 4: pixels 0-12 (13px wide, widest)
- Left frame 0: pixels 7-11, frame 4: pixels 3-15 (widest)
- Used for both ground detection (find_mark_row) and wall collision (wall_at_feet)

### Debug Overlay (F12)

Toggle with F12 to visualize collision:

- Red pixels: wall mask (any non-background tile pixel)
- Green pixels: mark mask (all-white tile row 0)
- Blue outline: player bounding box
- Yellow line + dots: mark test points at actual FeetMask positions (4 rows below feet)
- Cyan dots: wall test points at feet_y - 1, at FeetMask positions
- Magenta: active collision hits

### Newtypes Added

- `Score`, `Lives`, `FirePower` for HUD state (replacing raw u32/u16)
- `FeetMask(u16)` for sprite foot pixel patterns
- All with proper derives and `#[must_use]`

### Code Quality

- All `.expect()` / `.unwrap()` / `panic!()` removed — error propagation via `Result`
- `main.rs` uses `run() -> Result<(), String>` wrapper
- All positions integer (`i32`) — no fractional pixels in game logic
- Zero warnings from `cargo build`, `cargo clippy`, `cargo fmt --check`

---

## Phase 3: Screen Transitions (2026-04-10)

### Level Structure

- `Level` struct in `level.rs`: grid dimensions, screen array, start position
- Level 1: 3×3 grid (9 screens), start at screen index 3 (Screen4, middle-left)
- Player starts at X=200, Y=160 (from Level1.1.asm line 18)

### Transition Logic

From original TestNextScreen (MissionAD40+.asm lines 1002-1113):

| Trigger | Action | New position |
|---------|--------|-------------|
| X >= 314 | screen + 1 | X = 0 |
| X <= -10 | screen - 1 | X = 304 |
| Y <= -21 | screen - x_size (3) | Y += 199 |
| Y >= 179 | screen + x_size (3) | Y -= 198 |

- Bounds checking prevents transitions off the grid edges
- F1/F2 debug navigation retained

---

## Phase 4: Enemies and AI (2026-04-10)

### Enemy Data Pipeline

- `tools/extract_enemies.py` — ASM parser that extracts all 114 enemies from Level1.1.asm
  - Evaluates expressions (208+16 → 224)
  - Parses EN_* movetable commands
  - Handles `initial_frame` (CurrFrame phase offset for staggered animations)
  - Strips tab-separated ASM comments (no `;` prefix)
  - Generates `assets/levels/level1/screens.ron` with correct data
- Previous hand-converted screens.ron had errors: wrong positions, missing initial_frame offsets, wrong movetable coordinates

### Data Structures

- `EnemyDef` — RON-deserializable definition with sprite, type, position, speed, animation, AI table
- `Enemy` — runtime state: current position/speed, animation frame/counter, AI index, wait counter, dead flag
- `EnemyType` — 16 variants (Enemy, Hurt, Coin, Health, Exit, FollowX/Y, Ride, Jump, Dummy, etc.)
- `MoveCommand` — 12 AI commands (Seek, Wait, Anim, AnimSpeed, Move, SetSpeed, Jump, Kill, End, etc.)
- `LevelEnemyData` / `ScreenEnemyData` for RON deserialization (HashMap<u32, ScreenEnemyData>)

### Sprite Rendering

- `SpriteCache` loads all unique enemy sprite PNGs (33 textures)
- Case-insensitive file lookup (RON has "Rope", disk has "rope.png")
- Special case: "ppp3" → "3ppp.png"
- Vertical sprite sheets: frames stacked top-to-bottom, each frame = PNG_width × enemy_height
- `render_frame() = start_frame + curr_frame` indexes into the sprite sheet

### AI Command System

Matches MoveEnemies → TestTags (MissionAD40+.asm line 1275):

| Command | Behavior | Blocking? |
|---------|----------|-----------|
| Seek(x,y) | Move toward target using x_speed/y_speed | Yes (until target reached) |
| Wait(frames,0) | Countdown timer | Yes (until counter = 0) |
| Anim(start,count) | Set animation range, reset counters | No |
| AnimSpeed(speed,0) | Set animation speed | No |
| Move(x,y) | Teleport to position | No |
| SetSpeed(xs,ys) | Set x_speed/y_speed | No |
| Jump(index,0) | Jump to command index, re-execute | No (immediate) |
| Kill | Mark enemy dead | Terminal |
| End(0,0) | Stop processing | Terminal |

- Non-blocking commands chain in same frame (max 20 per frame to prevent infinite loops)
- Animation ticks separately: speed_counter increments each frame, frame advances when > anim_speed

### Player-Enemy Collision (combat.rs)

Matches TestSprCollision → TestEnemyTypes (MissionAD40+.asm lines 700-867):

- AABB collision with duck compensation: Y+11, height-9 (effective duck height = 12px)
- Enemy width = (width_words - 1) × 16 (subtracts Amiga blitword)
- Type-specific handling:

| Type | Effect | Enemy dies? |
|------|--------|-------------|
| Enemy/Hurt | -1 life, 120 frames invulnerability, respawn | No |
| Coin | +points (type_data) | Yes |
| Health | +lives (type_data, max 6) | Yes |
| FollowX | Move player X by type_data | No |
| FollowY | Move player Y by type_data, clear fall | No |
| Ride | Player stands on enemy (from above check) | No |
| RideAndFollow | Ride + move player X | No |
| Exit | Trigger level transition flag | No |
| Jump | Force player jump | No |

- Invulnerability: 120 frames, player sprite flashes (alternating visibility every 4 frames)
- HudState updated live (score, lives)

---

## Phase 5: Combat — Shooting, Explosions (2026-04-10)

### Fire System (effects.rs)

From original TestShoot (MissionAD40+.asm lines 906-1000):

- **Fire button:** Left/Right Ctrl
- **Firepower:** cost 2 per shot, regenerates +1/frame when not firing, max 126
- **Projectile:** 4px/frame, 8 steps = 32px range (short weapon), one active at a time
- **Position:** relative to player X+4, Y+7 (Y+9 extra when ducking)
- **Animation:** 3 frames, speed 2, using extracted fire sprites (`fire_left.png` / `fire_right.png`)

### Fire vs Enemy (TestFireEnemies, lines 613-685)

- Pixel-perfect collision: fire sprite opaque pixels vs enemy current animation frame
- Enemy type filter matches ASM (`enemy_Type_Enemy` only)
- Damage: 1 HP per hit
- On hit: wall explosion at fire position, fire deactivated
- On kill (hits = 0): enemy marked dead, large explosion at enemy position, points added to score

### Fire vs Wall (TestFireWall, lines 687-698)

- Pixel-perfect collision: fire sprite opaque pixels tested against wall mask
- Fixes early-hit artifacts where explosion appeared before the wall
- On hit: wall explosion at fire position, fire deactivated

### Explosions

- **Large explosion:** 15 frames, **32×38px** (2 Amiga sprites side by side), re-extracted from explosion.data
  - Original explosion.png was only 16px wide (one sprite half) — fixed by decoding both sprites
- **Wall explosion:** 9 frames, 16×10px, drifts down 1px/frame (single sprite, was already correct)
- Both use horizontal sprite sheets from assets/sprites/
- Explosions cleared on screen transition

### Fire Sprite

- Extracted from ASM SpriteFireANL/SpriteFireANR hardware sprite data (lines 3071-3100)
- 16×2 pixels, 3 animation frames, vertical sprite sheet
- Palette: yellow ($0ff0), orange ($0f71), red ($0a00) from copper list FirecopCols
- Separate left/right sprites (fire_left.png, fire_right.png)

### Pixel-Perfect Collision (Amiga CLXDAT Emulation)

The Amiga uses hardware sprite collision detection via the CLXDAT register, which is pixel-perfect — any overlap of non-transparent pixels triggers collision. Implementation:

1. **AABB pre-filter:** fast bounding box reject for non-overlapping sprites
2. **Pixel-by-pixel test:** in the overlap rectangle, check if both sprites have opaque pixels at each position
3. **CPU-side image data:** stored alongside GPU textures for all sprites
   - `PlayerSprites` stores walk/fire/duck images (Image)
   - `SpriteCache` stores `SpriteData { texture, image }` per enemy sprite
4. **Frame-correct sampling:** player pixels read from correct animation frame in horizontal sheet, enemy pixels from vertical sheet

### HUD Integration

- Score updates on coin pickup and enemy kills
- Lives update on damage/health pickup
- Firepower bar reflects current firepower level
- Player flashes during 120-frame invulnerability

---

## Phase 7: Game States — Intro, Game Over, Outro (2026-04-10)

### State Machine (states.rs)

| State | Description | Transition |
|-------|-------------|-----------|
| Intro | Full ASM flow: Presents fades, logo/case/intro cycle, typewriter text, clear effects | Fire → Playing |
| Playing | Active gameplay with all systems | Lives=0 → GameOver, Exit → Outro |
| GameOver | Dimmed screen + "GAME OVER" sprite, score visible | Fire → Intro (after 60 frames) |
| Outro | OutroPic + "CONGRATULATIONS!" | Fire → Intro (after 60 frames) |

### Assets Used

- `BountyHunterLogo.png` (320×141) — title logo
- `IntroPIcture.png` (320×142) — intro artwork
- `gamover.png` (63×12) — "GAME OVER" text sprite
- `OutroPic.png` (320×142) — outro artwork

### Game Reset on New Game

Starting a new game resets: HudState (score, lives, firepower), player position, screen index, enemies, fire projectile, explosions, invulnerability.

---

## Phase 8: ASM Parity Passes and Fixes (2026-04-10)

### Intro Parity and Placement

- Start from intro is now fire-only (not jump/space).
- Intro default framebuffer is 320x256, with gameplay allowed to use 200px play area + lower spare area.
- `Presents` phase follows ASM timing/counter behavior:
  - first fade in/out
  - switch image at the same counter point
  - second fade in/out
- `Presents` palette cycling uses decoded ASM `Färger` tables (bright/mid/dark triplet).
- `Presents` vertical position was corrected to match original blit placement (`Y=78` in game coordinates).
- Text clear effect now follows ASM big-endian counter behavior (downward then upward stripe clear).
- Long intro text line clipping was fixed after the resolution/placement parity corrections.

### Projectile Collision Fidelity

- Fire-to-wall collision now samples the actual visible fire pixels each frame/direction (no coarse edge test).
- Fire-to-enemy collision now samples fire pixels against the enemy’s active rendered frame image.
- Result: right-facing shots no longer detonate early in front of walls/enemies.

### Player Fire Animation Rows (RobotSprites row 3/4)

- Verified from ASM `SpriteData` that `spr_LeftFire`/`spr_RightFire` map to `RoboSprites + (4096*2)` / `+(4096*3)`.
- Verified asset extraction mapping from `RobotSprites.png`:
  - `player_fire_left.png` = row at `y=60`
  - `player_fire_right.png` = row at `y=90`
- Fire rows are now used both for rendering and player-enemy pixel collision shape when firing.
- Duck still overrides fire rows, matching `MoveGubbe` behavior.
- Fire pose state is now tied to active fire state (`Fire`) and firepower gating, closer to `GetJoystick`/`TestShoot` ordering.

### HUD Time Counter (ASM Misc parity)

- HUD timer now decrements every 50 Hz gameplay tick until it reaches 0 (clamped).
- Verified against `Misc` in ASM: reaching 0 does not itself trigger GameOver; GameOver is triggered by other game logic (e.g. lives below zero).

### Verification Runs

- `cargo check` passed after each parity patch.
- `cargo clippy --all-targets` passed after each parity patch.
- `cargo test` passed after each parity patch.

---

### Extra Life Cheat (F3) — port of original "+1 Life" cheat

- Pressing **F3** during gameplay adds one life, capped at `MAX_LIVES` (6).
- Port of the cheat present in `MissionAD40+.asm` (the `+` in the filename denotes
  the *CHEAT VERSION*, as stated in the intro string at line 2513:
  `'BOUNTY HUNTER CHEAT VERSION'`).
- Original implementation (`GetKeys`, lines 265–275):

  ```asm
  .cheat    cmp.b   #$a4,d0        ; specific key scancode
            bne.s   .rts
            addq.w  #1,Lives        ; +1 life
  ```

- Implemented in `main.rs` Playing branch, next to the F1/F2 screen-nav debug keys.
  We use **F3** since the original Amiga scancode doesn't translate directly to a
  PC keyboard; F3 keeps it in the function-key family with the other debug keys.

---

## Phase 9: Audio Integration (2026-04-14)

Wired up `AudioEngine` calls throughout the gameplay code so that when the mixer
(implemented in `src/audio.rs` by a parallel pass) becomes functional, the
correct sounds fire at the correct moments. Triggers match the ASM source
(`Original/MissionAD40+.asm`).

### Engine lifecycle

- `AudioEngine::new().await` is created in `run()` alongside the other asset
  loads and passed by reference to subsystems.
- `audio.tick()` is called once per 50 Hz fixed-timestep game tick.

### State-transition music (main.rs)

- Startup (`state = GameState::Intro`): `MusicId::Intromus` at position 0.
- Intro -> Playing (start game): `MusicId::Level1` at position 0.
- Playing -> GameOver: `MusicId::Intromus` at position 44 (ASM line 295).
- Playing -> Outro (exit tile): `MusicId::Outro` at position 0.
- GameOver -> Intro: `MusicId::Intromus` at position 0.
- Outro -> Intro: `MusicId::Intromus` at position 0.
- `MusicId::Level2` is preloaded but not yet triggered (level 2 loading not
  wired up in the game loop yet).

### Debug keys (main.rs)

- `F4` toggles music mute.
- `F5` toggles SFX mute.

### SFX triggers

- **Jump** (`player.rs`): fired when the grounded player starts a jump.
- **Step** (`player.rs`): fired when the walk animation advances and
  `anim_frame % 8 == 0`, yielding two steps per 16-frame walk cycle
  (left foot / right foot), matching ASM `GetJoystick` lines 1222/1226.
- **EnemyShoot** (`effects.rs` `update_fire`): fired on new projectile
  creation. ASM label is misleading; the sound is the player's shot
  (ASM line 917).
- **WallShoot** (`effects.rs` `process_fire_collisions`): fired on wall
  hit AND on enemy hit (ASM lines 691-692).
- **DieEnemy** (`effects.rs`): fired when an enemy's hit points reach 0
  from fire damage (ASM line 668).
- **GetCoin** / **GetHealth** (`combat.rs`): fired on coin/health pickup
  (ASM lines 857/862).
- **BountyDie** (`combat.rs`): fired when the final life is lost
  (ASM line 787).

### Signature changes

- `Player::update` gains an `audio: &AudioEngine` parameter.
- `combat::check_collisions` gains an `audio: &AudioEngine` parameter.
- `effects::update_fire` gains an `audio: &AudioEngine` parameter.
- `effects::process_fire_collisions` gains an `audio: &AudioEngine` parameter.

All changes use the `SfxId`, `MusicId`, `MusicStartPos`, and `Volume` newtypes
defined in `types.rs` — no raw primitives crossing audio boundaries.

---

## Phase 11: Self-Contained Binary (2026-04-14)

Embedded all runtime assets into the executable via `include_dir` so the final
binary is a single self-contained file — no `assets/` directory needed next to
it when shipping.

### Changes

- New `src/assets.rs` wraps `include_dir!("$CARGO_MANIFEST_DIR/assets")` and
  exposes `bytes`, `text`, `load_image`, `load_texture` helpers.
- All `load_image` / `load_texture` / `fs::read` / `read_to_string` call sites
  now go through the embedded store. Asset paths are relative to `assets/`
  (e.g. `"level1/background1.png"`).
- `SpriteCache::build_filename_map` now iterates `ASSETS.get_dir("level1")`
  instead of `fs::read_dir("assets/level1")`.
- `mod_player::read_mod_file` only accepts a filesystem path, so
  `audio::read_mod_from_bytes` stages each embedded MOD in a tempfile
  (`$TMPDIR/bh-<pid>-<ptr>.mod`), loads, and unlinks. A later audio-engine
  swap (Pertylizer) is expected to remove this indirection.
- `PlayerSprites::load`, `FireSprites::load`, `Hud::load`, `IntroAssets::load`
  lose their `async` qualifier — asset decode is fully synchronous now.

Release binary: ~3.3 MB (1.3 MB assets baked in). Tested by copying the
executable to `/tmp/` and running with no `assets/` directory present.

---

## Phase 10: CLI Options (2026-04-14)

Added a dependency-free command-line parser (`src/cli.rs`) so window size,
fullscreen mode, and audio output device can be overridden at launch without
touching code.

### Flags

- `--width <N>` / `--height <N>` — window dimensions in pixels.
- `--size <WxH>` — shorthand for both dimensions (accepts `x`, `X`, or `*`).
- `--fullscreen` — start in fullscreen mode.
- `--audio-device <NAME>` — select audio output device by case-insensitive
  name match (exact match wins, otherwise first substring hit).
- `--list-audio-devices` — print all `cpal` output devices, mark the default,
  and exit.
- `-h` / `--help` — print usage and exit.

### Wiring

- `window_conf()` in `main.rs` calls `cli::parse()` to pick up
  `width`/`height`/`fullscreen` before macroquad creates the window.
- `AudioEngine::new(device_name: Option<&str>)` takes the override; when
  `Some`, `try_init` routes through `find_output_device` instead of
  `host.default_output_device()`. Missing device => no-op audio (same as
  headless mode).
- Uses the non-deprecated `DeviceTrait::description()` API for enumeration.

---

## Decisions and Design Choices

| Decision                                              | Rationale                                                                             |
|-------------------------------------------------------|---------------------------------------------------------------------------------------|
| Use .iff with ImageMagick instead of parsing .r/.mask | IFF is a self-contained format with palette, ImageMagick handles it directly          |
| RON for level data                                    | Rust-native format, easy serialization with serde                                     |
| `cpal` + `mod_player` for audio                       | Pure-Rust MOD playback with native Bxx/Dxx loop handling; thin mixer on cpal stream   |
| Dedicated audio thread                                | `cpal::Stream` is `!Send`; parked thread owns it, game thread sends via lock-free chan |
