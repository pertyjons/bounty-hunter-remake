//! Web Audio pulls stereo blocks on the same thread as the game.

use std::cell::{Cell, RefCell};

use super::*;

const CHANNELS: usize = 2;
const BLOCK_FRAMES: usize = 1024;

thread_local! {
    static RATE: Cell<Option<SampleRate>> = const { Cell::new(None) };
    static OUTPUT: RefCell<Option<Mixer>> = const { RefCell::new(None) };
}

pub(super) fn try_init(
    music_muted: Arc<AtomicBool>,
    sfx_muted: Arc<AtomicBool>,
    _device_name: Option<&str>,
) -> Result<Sender<AudioCommand>, InitError> {
    let rate = RATE
        .get()
        .ok_or_else(|| InitError("Web Audio unavailable".into()))?;
    let (sender, mixer) = Mixer::new(rate, music_muted, sfx_muted)?;
    OUTPUT.set(Some(mixer));
    Ok(sender)
}

#[wasm_bindgen::prelude::wasm_bindgen]
pub fn set_audio_sample_rate(hz: u32) {
    RATE.set(Some(SampleRate(hz)));
}

// The browser may suspend playback while the game keeps ticking. Drain
// commands on the game thread so changes never wait for an audio callback.
pub(super) fn process_commands() {
    OUTPUT.with_borrow_mut(|output| {
        if let Some(mixer) = output {
            mixer.process_commands();
        }
    });
}

#[wasm_bindgen::prelude::wasm_bindgen]
pub fn audio_block() -> Option<Vec<f32>> {
    OUTPUT.with_borrow_mut(|output| {
        let mixer = output.as_mut()?;
        let mut samples = vec![0.0; BLOCK_FRAMES * CHANNELS];
        mixer.render(&mut samples, CHANNELS);
        Some(samples)
    })
}
