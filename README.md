# Bounty Hunter Remake

<p align="center">
  <img src="assets/pics/BountyHunterLogo.png" alt="Bounty Hunter Logo" width="480">
</p>

> **Notice:** this conversion from 68000 assembly to Rust was carried out
> with heavy assistance from [Claude Code](https://claude.com/claude-code)
> (CLI 2.1.107, model Claude Opus 4.6). The code is provided **as-is** —
> the maintainer takes **no responsibility** for any damage, data loss,
> or other consequences resulting from its use. Use at your own risk.

A faithful Rust/macroquad remake of **Bounty Hunter** — the 2D platformer
originally written in 68000 assembly for the Amiga 500 (1995–1996).

Target platforms: **Linux, macOS, Windows**. The game compiles to a single
self-contained executable (~3 MB) with all assets embedded — no data
directory needed to ship alongside the binary.

## The original

<p align="center">
  <img src="assets/pics/IntroPIcture.png" alt="Bounty Hunter intro picture" width="480">
</p>

- Original Amiga game: https://aminet.net/package/game/jump/BountyHV10
- Gameplay footage on YouTube: https://www.youtube.com/watch?v=QUIfLg0oBNE

The original source lives under `Original/` (read-only reference — never
modified). `Original/MissionAD40+.asm` is the authoritative engine
revision; the Rust port cross-references it line-by-line so behaviour
stays bit-for-bit faithful where it matters (50 Hz PAL timing,
pixel-perfect CLXDAT-style sprite collision, ProTracker MOD music with
`Bxx` jump loops, original SFX periods and cooldowns).

## Running

```bash
cargo run --release
```

### CLI flags

```
--width <N>              Window width in pixels
--height <N>             Window height in pixels
--size <WxH>             Window size shorthand (e.g. 1280x800)
--fullscreen             Start in fullscreen mode
--audio-device <NAME>    Override the default audio output
                         (case-insensitive name match or index)
--list-audio-devices     List available audio output devices and exit
-h, --help               Show help
```

Example:

```bash
cargo run --release -- --size 1280x800 --audio-device pipewire
```

### In-game keys

| Key        | Action                           |
|------------|----------------------------------|
| Arrows     | Move / duck                      |
| Space      | Jump                             |
| Ctrl       | Fire                             |
| F1 / F2    | Debug: previous / next screen    |
| F3         | Debug: grant an extra life       |
| F4 / F5    | Toggle music / SFX mute          |
| F12        | Toggle collision overlay         |
| Esc        | Quit                             |

## Building

Requires Rust 1.85 or newer (edition 2024).

```bash
cargo build --release         # produces target/release/bounty-hunter
```

### System dependencies (Linux)

```
sudo apt-get install libasound2-dev pkg-config libxkbcommon-dev libwayland-dev
```

macOS and Windows build with nothing beyond the Rust toolchain.

## Project layout

| Path                 | Purpose                                              |
|----------------------|------------------------------------------------------|
| `src/`               | Rust source (single crate — see `CLAUDE.md`)         |
| `assets/`            | Converted assets (PNG, RON, MOD, raw PCM)            |
| `Original/`          | Original Amiga sources + IFF graphics (read-only)    |
| `PROGRESS.md`        | Phase-by-phase conversion log                        |
| `PLAN.md`            | High-level porting strategy                          |
| `CLAUDE.md`          | Coding conventions and project rules                 |

## Tech

- [macroquad](https://crates.io/crates/macroquad) — windowing, rendering, input
- [cpal](https://crates.io/crates/cpal) — cross-platform audio output
- [mod_player](https://crates.io/crates/mod_player) — ProTracker MOD decoding
- [include_dir](https://crates.io/crates/include_dir) — asset embedding
- [serde](https://crates.io/crates/serde) + [ron](https://crates.io/crates/ron) — level / SFX metadata

## Credits

The original **MissionAD / Bounty Hunter** (1995–96) was written by
**Per Jonsson & Buster Blom** under the group **DeadZoft** — see the
header of `Original/MissionAD40+.asm`. This Rust remake is maintained
by Per Jonsson.
