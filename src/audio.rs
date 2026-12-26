//! Shared MOD and sound effect mixer for native and browser playback.
//! Both backends drain the same command queue before rendering a buffer.
//!
//! Music loops honour ProTracker `Bxx` position-jump effects, which `mod_player`
//! implements natively — no explicit loop logic needed here.
//!
//! On systems without an audio device (CI, headless, missing assets), the engine
//! degrades to a silent no-op — every public method becomes a cheap no-op rather
//! than panicking or returning errors.

use std::collections::HashMap;
use std::sync::Arc;
use std::sync::atomic::{AtomicBool, Ordering};

use arrayvec::ArrayVec;
use dasp_sample::{FromSample, Sample};

#[cfg(not(target_arch = "wasm32"))]
mod native;
#[cfg(target_arch = "wasm32")]
mod web;

use crossbeam_channel::{Receiver, Sender, bounded};
#[cfg(not(target_arch = "wasm32"))]
use native::try_init;
use serde::Deserialize;
#[cfg(target_arch = "wasm32")]
use web::try_init;

use crate::types::{MusicId, MusicStartPos, SampleRate, SfxId, Volume};

// ---------------------------------------------------------------------------
// Constants
// ---------------------------------------------------------------------------

/// Maximum number of simultaneously active SFX voices.
const MAX_SFX_VOICES: usize = 4;

/// Capacity of the command channel (game-thread to audio-thread).
const COMMAND_CHANNEL_CAPACITY: usize = 64;

/// PAL Paula clock divided to give playback rate: rate_hz = AMIGA_CLOCK / period.
const AMIGA_CLOCK_PAL: f32 = 3_546_895.0;

/// Playback rate used for SFX entries whose `period` field is zero
/// (Amiga note C-2 reference rate).
const AMIGA_DEFAULT_SFX_HZ: f32 = 8287.0;

/// Embedded-asset paths (relative to `assets/`).
const MUSIC_DIR: &str = "audio/music";
const SFX_DIR: &str = "audio/sfx";
const SFX_META_PATH: &str = "audio/sfx.ron";

// ---------------------------------------------------------------------------
// SFX metadata (loaded from RON)
// ---------------------------------------------------------------------------

#[derive(Debug, Deserialize)]
struct SfxMeta {
    period: u16,
    volume: u8,
    wait_frames: u16,
}

#[derive(Debug, Deserialize)]
struct SfxMetaFile {
    entries: HashMap<String, SfxMeta>,
}

// ---------------------------------------------------------------------------
// Public engine
// ---------------------------------------------------------------------------

/// Handle to the audio engine. Safe to call from the game thread — all methods
/// forward into a channel and never block.
#[derive(Clone)]
pub(crate) struct AudioEngine {
    inner: Arc<AudioInner>,
}

struct AudioInner {
    /// `None` when running in no-op mode (no device, missing assets, etc.).
    sender: Option<Sender<AudioCommand>>,
    /// Live mute state for the music bus, shared with the mixer thread so the
    /// render loop reads it directly — no command round-trip.
    music_muted: Arc<AtomicBool>,
    /// Live mute state for the SFX bus, shared with the mixer thread.
    sfx_muted: Arc<AtomicBool>,
}

impl AudioEngine {
    /// Create a new engine. On systems without an audio device (CI, headless),
    /// returns a silent no-op engine — never errors at the call site.
    ///
    /// `device_name`, if set, selects an output device by case-insensitive
    /// substring match instead of the host default. If no device matches,
    /// audio degrades to no-op.
    pub(crate) async fn new(device_name: Option<&str>) -> Self {
        let music_muted = Arc::new(AtomicBool::new(false));
        let sfx_muted = Arc::new(AtomicBool::new(false));
        let sender = match try_init(
            Arc::clone(&music_muted),
            Arc::clone(&sfx_muted),
            device_name,
        ) {
            Ok(s) => Some(s),
            Err(e) => {
                macroquad::prelude::warn!("[audio] disabled: {e}");
                None
            }
        };
        Self {
            inner: Arc::new(AudioInner {
                sender,
                music_muted,
                sfx_muted,
            }),
        }
    }

    fn send(&self, cmd: AudioCommand) {
        if let Some(sender) = &self.inner.sender {
            // Drop on full to avoid blocking the game thread.
            let _ = sender.try_send(cmd);
            #[cfg(target_arch = "wasm32")]
            web::process_commands();
        }
    }

    /// Start playing a music track from the given orderlist position.
    /// Replaces any currently playing track.
    pub(crate) fn play_music(&self, id: MusicId, start_pos: MusicStartPos) {
        self.send(AudioCommand::PlayMusic(id, start_pos));
    }

    /// Stop the currently playing music (if any).
    #[allow(dead_code)]
    pub(crate) fn stop_music(&self) {
        self.send(AudioCommand::StopMusic);
    }

    /// Trigger a sound effect. Ignored if the SFX is still in cooldown from
    /// a recent trigger (matches ASM `sound_Wait`).
    pub(crate) fn play_sfx(&self, id: SfxId) {
        self.send(AudioCommand::PlaySfx(id));
    }

    /// Decrement all SFX cooldowns by one tick. Call once per 50 Hz game tick.
    pub(crate) fn tick(&self) {
        self.send(AudioCommand::Tick);
    }

    /// Set the music bus volume (0.0..=1.0).
    #[allow(dead_code)]
    pub(crate) fn set_music_volume(&self, v: Volume) {
        self.send(AudioCommand::SetMusicVolume(v.clamped().as_f32()));
    }

    /// Set the SFX bus volume (0.0..=1.0).
    #[allow(dead_code)]
    pub(crate) fn set_sfx_volume(&self, v: Volume) {
        self.send(AudioCommand::SetSfxVolume(v.clamped().as_f32()));
    }

    /// Toggle the music bus between full volume and silence.
    /// Returns the new mute state.
    pub(crate) fn toggle_music_mute(&self) -> bool {
        !self.inner.music_muted.fetch_xor(true, Ordering::Relaxed)
    }

    /// Toggle the SFX bus between full volume and silence.
    /// Returns the new mute state.
    pub(crate) fn toggle_sfx_mute(&self) -> bool {
        !self.inner.sfx_muted.fetch_xor(true, Ordering::Relaxed)
    }
}

// ---------------------------------------------------------------------------
// Commands
// ---------------------------------------------------------------------------

#[allow(dead_code)]
enum AudioCommand {
    PlayMusic(MusicId, MusicStartPos),
    StopMusic,
    PlaySfx(SfxId),
    Tick,
    SetMusicVolume(f32),
    SetSfxVolume(f32),
}

// ---------------------------------------------------------------------------
// Mixer state
// ---------------------------------------------------------------------------

struct SfxSample {
    data: Arc<[i8]>,
    amiga_hz: f32,
    default_volume: f32,
    wait_frames: u16,
}

struct SfxVoice {
    id: SfxId,
    pos: f32,
    rate_ratio: f32,
    volume: f32,
    data: Arc<[i8]>,
}

struct Mixer {
    output_rate: SampleRate,
    music_state: Option<mod_player::PlayerState>,
    /// Currently playing track, held directly to avoid per-sample lookups.
    music_active: Option<Arc<mod_player::Song>>,
    music_bank: Vec<Arc<mod_player::Song>>,
    sfx_bank: Vec<SfxSample>,
    active_voices: ArrayVec<SfxVoice, MAX_SFX_VOICES>,
    cooldowns: [u16; SfxId::COUNT],
    music_vol: f32,
    sfx_vol: f32,
    music_muted: Arc<AtomicBool>,
    sfx_muted: Arc<AtomicBool>,
    rx: Receiver<AudioCommand>,
}

impl Mixer {
    fn new(
        output_rate: SampleRate,
        music_muted: Arc<AtomicBool>,
        sfx_muted: Arc<AtomicBool>,
    ) -> Result<(Sender<AudioCommand>, Self), InitError> {
        let music_bank = load_music_bank()?;
        let sfx_bank = load_sfx_bank()?;

        let (tx, rx) = bounded::<AudioCommand>(COMMAND_CHANNEL_CAPACITY);

        let mixer = Self {
            output_rate,
            music_state: None,
            music_active: None,
            music_bank,
            sfx_bank,
            active_voices: ArrayVec::new(),
            cooldowns: [0; SfxId::COUNT],
            music_vol: Volume::FULL.as_f32(),
            sfx_vol: Volume::FULL.as_f32(),
            music_muted,
            sfx_muted,
            rx,
        };

        Ok((tx, mixer))
    }

    fn process_commands(&mut self) {
        while let Ok(cmd) = self.rx.try_recv() {
            match cmd {
                AudioCommand::PlayMusic(id, start_pos) => {
                    if let Some(song) = self.music_bank.get(id.index()) {
                        let channels = song.format.num_channels;
                        let mut state =
                            mod_player::PlayerState::new(channels, self.output_rate.as_u32());
                        state.song_pattern_position = start_pos.as_u32();
                        self.music_state = Some(state);
                        self.music_active = Some(Arc::clone(song));
                    }
                }
                AudioCommand::StopMusic => {
                    self.music_state = None;
                    self.music_active = None;
                }
                AudioCommand::PlaySfx(id) => self.trigger_sfx(id),
                AudioCommand::Tick => {
                    for c in &mut self.cooldowns {
                        if *c > 0 {
                            *c -= 1;
                        }
                    }
                }
                AudioCommand::SetMusicVolume(v) => self.music_vol = v.clamp(0.0, 1.0),
                AudioCommand::SetSfxVolume(v) => self.sfx_vol = v.clamp(0.0, 1.0),
            }
        }
    }

    fn trigger_sfx(&mut self, id: SfxId) {
        let idx = id.index();
        if self.cooldowns[idx] != 0 {
            return;
        }
        let Some(sample) = self.sfx_bank.get(idx) else {
            return;
        };
        if sample.data.is_empty() {
            return;
        }

        let rate_ratio = sample.amiga_hz / self.output_rate.as_f32();
        let voice = SfxVoice {
            id,
            pos: 0.0,
            rate_ratio,
            volume: sample.default_volume,
            data: Arc::clone(&sample.data),
        };

        if self.active_voices.is_full() {
            if let Some(slot) = self.active_voices.iter().position(|v| v.id == id) {
                self.active_voices[slot] = voice;
            } else {
                return;
            }
        } else {
            let _ = self.active_voices.try_push(voice);
        }

        self.cooldowns[idx] = sample.wait_frames;
    }

    fn render<T: Sample + FromSample<f32>>(&mut self, output: &mut [T], channels: usize) {
        for frame in output.chunks_mut(channels) {
            let (mut l, mut r) = self.next_stereo_frame();
            l = l.clamp(-1.0, 1.0);
            r = r.clamp(-1.0, 1.0);
            match channels {
                0 => {}
                1 => {
                    frame[0] = T::from_sample((l + r) * 0.5);
                }
                _ => {
                    frame[0] = T::from_sample(l);
                    frame[1] = T::from_sample(r);
                    frame[2..].fill(T::EQUILIBRIUM);
                }
            }
        }

        self.active_voices
            .retain(|v| v.pos + 1.0 < v.data.len() as f32);
    }

    fn next_stereo_frame(&mut self) -> (f32, f32) {
        let mut l = 0.0_f32;
        let mut r = 0.0_f32;

        // Always step the player so a mid-song mute/un-mute resumes in-place
        // rather than freezing the playhead.
        let music_muted = self.music_muted.load(Ordering::Relaxed);
        if let (Some(state), Some(song)) = (self.music_state.as_mut(), self.music_active.as_ref()) {
            let (ml, mr) = mod_player::next_sample(song, state);
            if !music_muted && self.music_vol > 0.0 {
                let g = self.music_vol;
                l += ml * g;
                r += mr * g;
            }
        }

        let sfx_muted = self.sfx_muted.load(Ordering::Relaxed);
        let sfx_gain = if sfx_muted { 0.0 } else { self.sfx_vol };
        if sfx_gain > 0.0 {
            for v in &mut self.active_voices {
                let pos = v.pos;
                let i0 = pos as usize;
                let i1 = i0 + 1;
                let len = v.data.len();
                if i1 >= len {
                    // Will be reaped after the frame loop.
                    continue;
                }
                let frac = pos - (i0 as f32);
                let s0 = f32::from(v.data[i0]) / 128.0;
                let s1 = f32::from(v.data[i1]) / 128.0;
                let s = s0 + (s1 - s0) * frac;
                let mixed = s * v.volume * sfx_gain;
                l += mixed;
                r += mixed;
                v.pos += v.rate_ratio;
            }
        } else {
            // Still advance so muted SFX don't stall when un-muted.
            for v in &mut self.active_voices {
                v.pos += v.rate_ratio;
            }
        }

        (l, r)
    }
}

// ---------------------------------------------------------------------------
// Initialisation
// ---------------------------------------------------------------------------

#[derive(Debug)]
struct InitError(String);

impl std::fmt::Display for InitError {
    fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        f.write_str(&self.0)
    }
}

// ---------------------------------------------------------------------------
// Asset loading
// ---------------------------------------------------------------------------

fn load_music_bank() -> Result<Vec<Arc<mod_player::Song>>, InitError> {
    let mut out: Vec<Arc<mod_player::Song>> = Vec::with_capacity(MusicId::COUNT);
    for id in MusicId::all() {
        let asset_path = format!("{MUSIC_DIR}/{}.mod", id.asset_name());
        let bytes = crate::assets::bytes(&asset_path)
            .ok_or_else(|| InitError(format!("missing embedded music file: {asset_path}")))?;

        // Wasm aborts on panic. Validate the entire embedded bank in native CI.
        let song = std::panic::catch_unwind(|| mod_player::read_mod_file_slice(bytes))
            .map_err(|_| InitError(format!("invalid embedded MOD: {asset_path}")))?;
        out.push(Arc::new(song));
    }
    Ok(out)
}

fn load_sfx_bank() -> Result<Vec<SfxSample>, InitError> {
    let meta_text = crate::assets::text(SFX_META_PATH)
        .ok_or_else(|| InitError(format!("missing embedded {SFX_META_PATH}")))?;
    let meta_file: SfxMetaFile =
        ron::from_str(meta_text).map_err(|e| InitError(format!("parse {SFX_META_PATH}: {e}")))?;

    let mut out: Vec<SfxSample> = Vec::with_capacity(SfxId::COUNT);
    for id in SfxId::all() {
        let name = id.asset_name();
        let raw_path = format!("{SFX_DIR}/{name}.raw");
        let bytes = crate::assets::bytes(&raw_path)
            .ok_or_else(|| InitError(format!("missing embedded {raw_path}")))?;
        // Raw unsigned bytes reinterpreted as signed PCM in-place (i8/u8 share
        // layout); `collect` into `Arc<[i8]>` avoids a second allocation.
        let data: Arc<[i8]> = bytes.iter().map(|&b| b as i8).collect();

        let meta = meta_file
            .entries
            .get(name)
            .ok_or_else(|| InitError(format!("sfx.ron missing entry: {name}")))?;
        let amiga_hz = if meta.period == 0 {
            AMIGA_DEFAULT_SFX_HZ
        } else {
            AMIGA_CLOCK_PAL / f32::from(meta.period)
        };
        out.push(SfxSample {
            data,
            amiga_hz,
            default_volume: f32::from(meta.volume) / 64.0,
            wait_frames: meta.wait_frames,
        });
    }
    Ok(out)
}

#[cfg(all(test, not(target_arch = "wasm32")))]
mod tests {
    use super::*;

    #[test]
    fn embedded_audio_decodes() {
        assert_eq!(load_music_bank().unwrap().len(), MusicId::COUNT);
        assert_eq!(load_sfx_bank().unwrap().len(), SfxId::COUNT);
    }

    #[test]
    fn mixer_writes_pcm_samples_and_silences_unused_channels() {
        let mut mixer = Mixer {
            output_rate: SampleRate(48_000),
            music_state: None,
            music_active: None,
            music_bank: Vec::new(),
            sfx_bank: Vec::new(),
            active_voices: ArrayVec::new(),
            cooldowns: [0; SfxId::COUNT],
            music_vol: 1.0,
            sfx_vol: 1.0,
            music_muted: Arc::new(AtomicBool::new(false)),
            sfx_muted: Arc::new(AtomicBool::new(false)),
            rx: bounded(1).1,
        };
        mixer.active_voices.push(SfxVoice {
            id: SfxId::Jump,
            pos: 0.0,
            rate_ratio: 1.0,
            volume: 1.0,
            data: Arc::from([64, -64, 0]),
        });

        let mut stereo_with_extra_channels = [0_u16; 4];
        mixer.render(&mut stereo_with_extra_channels, 4);
        assert_eq!(stereo_with_extra_channels, [49152, 49152, 32768, 32768]);

        let mut mono = [cpal::I24::from_sample(0.0_f32); 2];
        mixer.render(&mut mono, 1);
        assert_eq!(mono.map(|sample| sample.inner()), [-4_194_304, 0]);
    }
}
