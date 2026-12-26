# Bounty Hunter Remake

<p align="center">
  <img src="assets/pics/BountyHunterLogo.png" alt="Bounty Hunter Logo" width="480">
</p>

> **Notice:** this conversion from 68000 assembly to Rust was carried out
> with heavy assistance from [Claude Code](https://claude.com/claude-code)
> (CLI 2.1.107, model Claude Opus 4.6). The code is provided **as-is** —
> the maintainer takes **no responsibility** for any damage, data loss,
> or other consequences resulting from its use. Use at your own risk.

**Bounty Hunter** is a Rust/macroquad remake of the Amiga 500 platformer
originally written in 68000 assembly in 1995–1996. The current source includes
both levels and all 22 rooms, including the bonus room.

Download a prebuilt executable for Linux, macOS or Windows from
[GitHub Releases](https://github.com/pertyjons/bounty-hunter-remake/releases).
Graphics, maps, music and sound effects are embedded in the executable.

## Browser build

Install Rust, Bash, jq and Python 3. From the repository root, run

```bash
rustup target add wasm32-unknown-unknown
cargo install wasm-bindgen-cli --version 0.2.131 --locked
./web/build.sh
python3 -m http.server 8000 --bind 127.0.0.1 --directory target/web
```

Open [localhost:8000](http://localhost:8000/) in a WebGL browser with a keyboard.
Click **Play with sound** to enable Web Audio. Press Enter to skip the credits
and again to start playing. F4 toggles music and F5 toggles effects.
Close the tab to quit. The browser uses its default audio device.

The web build copies Miniquad's matching WebGL runtime from Cargo's dependency
cache. Keep the wasm-bindgen CLI version in sync with `Cargo.toml`.
Both audio backends use the same Rust mixer and read embedded MODs directly
from memory using a pinned upstream revision of mod_player.

In **Settings → Pages**, select **GitHub Actions** as the source.
The Pages workflow builds and tests the web artifact on pull requests to
`main`. Pushes and manual runs on `main` also deploy it to
[GitHub Pages](https://pertyjons.github.io/bounty-hunter-remake/).

## The original

<p align="center">
  <img src="assets/pics/IntroPIcture.png" alt="Bounty Hunter intro picture" width="480">
</p>

- Original Amiga game: https://aminet.net/package/game/jump/BountyHV10
- Gameplay footage on YouTube: https://www.youtube.com/watch?v=QUIfLg0oBNE

The original sources and graphics are preserved in `Original/`.
The remake uses `Original/MissionAD40+.asm` as its engine reference and
updates gameplay at the original PAL rate of 50 ticks per second.

## Running from source

Install the [build prerequisites](#building), then run this from the repository root.

```bash
cargo run --locked --release
```

### CLI flags

```
--width <N>              Window width in pixels
--height <N>             Window height in pixels
--size <WxH>             Window size shorthand (e.g. 1280x800)
--fullscreen             Start in fullscreen mode
--audio-device <NAME|INDEX>  Select an output by index or case-insensitive name substring
--list-audio-devices     List available audio output devices and exit
-h, --help               Show help
```

Example:

```bash
cargo run --release -- --size 1280x800 --audio-device pipewire
```

### In-game keys

Press Space or Enter (including keypad Enter) to skip the opening credits. On the title screen,
press Space, Enter, or Ctrl to start playing.

| Key | During gameplay |
|-----|-----------------|
| Left / Right | Move |
| Down | Duck |
| Space | Jump |
| Ctrl | Fire |
| F1 | Go to the previous screen and enter from the right |
| F2 | Go to the next screen and enter from the left (via the rope in the bonus room) |
| F3 | Gain one life, up to six |
| F4 / F5 | Toggle music / sound effects |
| F6 | Toggle invincibility. The hero takes no damage while **INVINCIBLE** appears below the HUD. |
| F12 | Toggle the collision overlay |
| Esc | Quit |

F1 and F2 step through rooms in file order within the current level.
Invincibility stays on across rooms and levels. Each new game starts with it off.
After Game Over, press Space or Ctrl to return to the intro.

## Building

Requires Rust 1.100.0 or newer (edition 2024).

```bash
cargo build --locked --release
```

Cargo writes the binary to `target/release/` as `bounty-hunter` on Linux and
macOS or `bounty-hunter.exe` on Windows.

### System dependencies (Debian and Ubuntu)

```
sudo apt-get install libasound2-dev pkg-config libxkbcommon-dev libwayland-dev
```

The macOS audio backend requires macOS 14.2 or newer.

## Publishing a release

1. Update `PROGRESS.md` with the changes since the previous release.
2. Set the package version in `Cargo.toml` to the new release number. Run
   `cargo build` to refresh the package entry in `Cargo.lock`.
3. Run `cargo fmt --check`, `cargo clippy --locked --all-targets -- -D warnings`
   and `cargo test --locked`. Commit the version, lockfile and progress log.
4. Merge the version commit into `main` on GitHub. On a push to `main`, the
   workflow builds and tests on Ubuntu, macOS and Windows. Once all three
   jobs pass, it creates the `v<version>` tag and GitHub Release, generates
   release notes and attaches the three executables. If that release already
   exists, the workflow skips publication.

See the [build and release workflow](.github/workflows/build.yml).

## Project layout

| Path                 | Purpose                                              |
|----------------------|------------------------------------------------------|
| `src/`               | Rust source (single crate — see `AGENTS.md`)         |
| `assets/`            | Converted assets (PNG, RON, MOD, raw PCM)            |
| `Original/`          | Original Amiga sources + IFF graphics (read-only)    |
| `PROGRESS.md`        | Phase-by-phase conversion log                        |
| `PLAN.md`            | High-level porting strategy                          |
| `AGENTS.md`          | Coding conventions and project rules                 |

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
