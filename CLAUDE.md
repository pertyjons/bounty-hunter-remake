# Bounty Hunter Remake — Project Instructions

## Language

All code, comments, UI strings, documentation, and commit messages in **English**.

## Project Phase

Active development — **no backward compatibility required**. Break APIs freely.

## Commands

**`git commit`**

```bash
git add --all
git commit -m "<short description of changes>"
```

**`new version`**

1. Update `PROGRESS.md` with latest changes
2. Update version number in `Cargo.toml`

## Context

Remake of **Bounty Hunter** (1995-96, Amiga 500) — a 2D platformer originally written in 68000 assembly.
Target: faithful recreation in Rust using macroquad, running on Windows, Linux, macOS.

Original assets and source in `Original/`. Converted assets in `assets/`. Conversion details in `PROGRESS.md`.

**`Original/` is read-only — NEVER modify, delete, or rename any files in that directory.**

**`Original/MissionAD40+.asm`** is the latest version of the game engine source and should be used as the primary reference for all reimplementation work. Other `.asm` files in `Original/` (e.g. `MissionAD38.asm`, `MissionAD39.asm`, `MissionAD40.asm`) are older revisions.

## Architecture

**Single crate** (for now — split when complexity warrants it).

| Module         | Purpose                                                     | 
|----------------|-------------------------------------------------------------|
| `main.rs`      | Entry point, window setup, main loop, render target scaling |
| `game.rs`      | Game struct, state machine, frame dispatch                  |
| `renderer.rs`  | 320×200 render target, tilemap rendering, sprite drawing    |
| `player.rs`    | Player movement, animation, state (walk/jump/fall/duck)     |
| `enemy.rs`     | Enemy logic, AI command execution, animation                |
| `collision.rs` | MarkMask/WallMask generation, mark/wall tests               |
| `combat.rs`    | Shooting, hit detection, damage                             |
| `effects.rs`   | Explosions (large + wall)                                   |
| `hud.rs`       | Score, lives, firepower bar, point-o-meter                  |
| `input.rs`     | Keyboard/gamepad abstraction                                |
| `level.rs`     | Level/screen/map data structures, loading                   |
| `intro.rs`     | Intro sequence                                              |
| `outro.rs`     | Outro sequence                                              |
| `states.rs`    | Game state enum                                             |
| `audio.rs`     | Music (MOD via mod_player) + SFX mixer, cpal output stream  |

**Frame loop:** macroquad `next_frame().await`. Fixed timestep accumulator targeting 50 FPS (PAL timing).

**Rendering:** All game rendering to a 320×200 `RenderTarget`, then scaled to window with nearest-neighbor. No
fractional pixel positions in game logic.

## Newtype Pattern (CRITICAL)

**NEVER use raw primitives** for domain concepts. **ALWAYS wrap in a newtype.**

```rust
// WRONG
fn move_player(x: i16, y: i16, speed: i16) { ... }
fn get_tile(index: u16) -> Rect { ... }

// RIGHT
fn move_player(pos: PixelPos, speed: PixelSpeed) { ... }
fn get_tile(index: TileIndex) -> Rect { ... }
```

**Raw primitives OK for:** loop counters, intermediate arithmetic, serialization/deserialization internals.

**Newtypes to define** (create as needed, collect in a `types.rs` module):

| Category        | Newtypes                                                    |
|-----------------|-------------------------------------------------------------|
| **Coordinates** | `PixelX`, `PixelY`, `PixelPos`, `TileX`, `TileY`, `TilePos` |
| **Indices**     | `TileIndex`, `ScreenIndex`, `EnemyId`, `SpriteFrame`        |
| **Dimensions**  | `PixelWidth`, `PixelHeight`, `WordWidth`                    |
| **Game values** | `HitPoints`, `Score`, `Lives`, `FirePower`, `Speed`         |
| **Timing**      | `FrameCount`, `AnimSpeed`, `Cooldown`                       |

All newtypes should derive `Debug, Clone, Copy, PartialEq, Eq` (and `Hash`, `PartialOrd`, `Ord` where appropriate). Use
`#[must_use]` on newtypes.

## Code Style

- Use `Self` in impl blocks, not the type name
- `thiserror` for error types — no manual `Display + Error` impls
- No `.unwrap()` / `.expect()` in production code — use `unwrap_or`, `?`, or `if let`
- `pub(crate)` for internal types — minimize public API surface
- `#[must_use]` on newtypes and builder methods
- No `unsafe` code without discussion
- Prefer `for` loops for hot paths (rendering, collision checks). Iterators for data loading and setup.

## Build & Code Quality

ALL must pass with **zero warnings or errors**:

```bash
cargo build
cargo clippy --all-targets
cargo test
cargo fmt --check
```

## Game Constants

Key values from the original Amiga version — keep these as named constants, not magic numbers:

| Constant          | Value                | Origin                 |
|-------------------|----------------------|------------------------|
| Screen resolution | 320×200              | Amiga low-res          |
| Tile size         | 8×8                  | Tileset grid           |
| Map size          | 40×25 tiles          | 320/8 × 200/8          |
| Tileset grid      | 40 columns × 32 rows | background1.png layout |
| Player height     | 21 px                | Hardware sprite        |
| Player width      | 16 px                | Hardware sprite        |
| Duck height       | 9 px                 | Ducking sprite         |
| Walk speed        | 1 px/frame           | ASM constant           |
| Frame rate        | 50 FPS               | PAL timing             |
| Max lives         | 6                    | Game design            |
| Max firepower     | 126                  | ASM constant           |

## Dependencies

| Crate                | Purpose                                          |
|----------------------|--------------------------------------------------|
| `macroquad`          | Windowing, rendering, input                      |
| `serde` + `ron`      | Level / SFX metadata deserialization             |
| `cpal`               | Cross-platform audio output stream               |
| `mod_player`         | ProTracker MOD decoder (honors Bxx/Dxx loops)    |
| `crossbeam-channel`  | Lock-free command channel (game → audio thread)  |
| `arrayvec`           | Bounded-capacity vector for active SFX voices    |
