//! Command-line argument parsing.
//!
//! Parsed twice: once from `window_conf()` (window size / fullscreen, before
//! macroquad creates the window) and once from `run()` (audio device override).
//! Keeping the parser dependency-free keeps startup cheap and avoids pulling
//! in `clap` just for a handful of flags.

#[cfg(not(target_arch = "wasm32"))]
mod native;
#[cfg(not(target_arch = "wasm32"))]
pub(crate) use native::parse;

#[derive(Debug, Clone, Default)]
pub(crate) struct CliArgs {
    pub(crate) width: Option<u32>,
    pub(crate) height: Option<u32>,
    pub(crate) fullscreen: bool,
    pub(crate) audio_device: Option<String>,
}

#[cfg(target_arch = "wasm32")]
pub(crate) fn parse() -> CliArgs {
    CliArgs::default()
}
