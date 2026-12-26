//! Web Audio pulls stereo blocks on the same thread as the game.

use std::cell::RefCell;

use super::*;

const OUTPUT_RATE: SampleRate = SampleRate(48_000);
const CHANNELS: usize = 2;
const BLOCK_FRAMES: usize = 1024;

thread_local! {
    static OUTPUT: RefCell<Option<Mixer>> = const { RefCell::new(None) };
}

pub(super) fn try_init(
    music_muted: Arc<AtomicBool>,
    sfx_muted: Arc<AtomicBool>,
    _device_name: Option<&str>,
) -> Result<Sender<AudioCommand>, InitError> {
    let (sender, mixer) = Mixer::new(OUTPUT_RATE, music_muted, sfx_muted)?;
    OUTPUT.set(Some(mixer));
    Ok(sender)
}

#[wasm_bindgen::prelude::wasm_bindgen]
pub fn audio_sample_rate() -> u32 {
    OUTPUT_RATE.as_u32()
}

#[wasm_bindgen::prelude::wasm_bindgen]
pub fn audio_block() -> Option<Vec<f32>> {
    OUTPUT.with_borrow_mut(|output| {
        let mixer = output.as_mut()?;
        mixer.process_commands();
        let mut samples = vec![0.0; BLOCK_FRAMES * CHANNELS];
        mixer.render(&mut samples, CHANNELS);
        Some(samples)
    })
}
