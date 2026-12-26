//! Desktop audio output and device selection.

use super::*;
use cpal::traits::{DeviceTrait, HostTrait, StreamTrait};
use cpal::{SampleFormat, SizedSample, StreamConfig};
use std::thread;

impl From<cpal::Error> for InitError {
    fn from(e: cpal::Error) -> Self {
        Self(e.to_string())
    }
}

pub(super) fn try_init(
    music_muted: Arc<AtomicBool>,
    sfx_muted: Arc<AtomicBool>,
    device_name: Option<&str>,
) -> Result<Sender<AudioCommand>, InitError> {
    let host = cpal::default_host();
    let device = match device_name {
        Some(name) => find_output_device(&host, name)?,
        None => host
            .default_output_device()
            .ok_or_else(|| InitError("no default output device".into()))?,
    };
    if let Ok(desc) = device.description() {
        eprintln!("[audio] using output device: {}", desc.name());
    }
    let supported = device.default_output_config()?;
    let sample_format = supported.sample_format();
    let config: StreamConfig = supported.into();
    let output_rate = SampleRate(config.sample_rate);
    let channels = config.channels as usize;

    let (tx, mixer) = Mixer::new(output_rate, music_muted, sfx_muted)?;

    // The stream is `!Send` on most platforms, so we build it on a dedicated
    // thread that keeps it alive for the lifetime of the engine.
    thread::Builder::new()
        .name("bh-audio".into())
        .spawn(move || {
            match build_stream(&device, config, sample_format, channels, mixer) {
                Ok(stream) => {
                    if let Err(e) = stream.play() {
                        eprintln!("[audio] failed to start stream: {e}");
                        return;
                    }
                    // Park forever; dropping this thread drops the stream.
                    loop {
                        thread::park();
                    }
                }
                Err(e) => eprintln!("[audio] failed to build stream: {e}"),
            }
        })
        .map_err(|e| InitError(format!("failed to spawn audio thread: {e}")))?;

    Ok(tx)
}

fn find_output_device(host: &cpal::Host, needle: &str) -> Result<cpal::Device, InitError> {
    let devices = host
        .output_devices()
        .map_err(|e| InitError(format!("enumerate output devices: {e}")))?;

    // Pure integer match => pick by listing index (as printed by
    // `--list-audio-devices`).
    if let Ok(want_idx) = needle.parse::<usize>() {
        return devices
            .enumerate()
            .find(|(i, _)| *i == want_idx)
            .map(|(_, d)| d)
            .ok_or_else(|| InitError(format!("audio device index out of range: {want_idx}")));
    }

    let needle_lc = needle.to_lowercase();
    let mut exact: Option<cpal::Device> = None;
    let mut partial: Option<cpal::Device> = None;
    for d in devices {
        let Ok(desc) = d.description() else { continue };
        let name_lc = desc.name().to_lowercase();
        if name_lc == needle_lc {
            exact = Some(d);
            break;
        }
        if partial.is_none() && name_lc.contains(&needle_lc) {
            partial = Some(d);
        }
    }

    exact
        .or(partial)
        .ok_or_else(|| InitError(format!("audio device not found: {needle}")))
}

fn build_stream(
    device: &cpal::Device,
    config: StreamConfig,
    sample_format: SampleFormat,
    channels: usize,
    mixer: Mixer,
) -> Result<cpal::Stream, InitError> {
    let err_fn = |e| eprintln!("[audio] stream error: {e}");

    let stream = match sample_format {
        SampleFormat::F32 => build_typed::<f32>(device, config, channels, mixer, err_fn)?,
        SampleFormat::I16 => build_typed::<i16>(device, config, channels, mixer, err_fn)?,
        SampleFormat::U16 => build_typed::<u16>(device, config, channels, mixer, err_fn)?,
        SampleFormat::I8 => build_typed::<i8>(device, config, channels, mixer, err_fn)?,
        SampleFormat::I24 => build_typed::<cpal::I24>(device, config, channels, mixer, err_fn)?,
        SampleFormat::I32 => build_typed::<i32>(device, config, channels, mixer, err_fn)?,
        SampleFormat::I64 => build_typed::<i64>(device, config, channels, mixer, err_fn)?,
        SampleFormat::U8 => build_typed::<u8>(device, config, channels, mixer, err_fn)?,
        SampleFormat::U24 => build_typed::<cpal::U24>(device, config, channels, mixer, err_fn)?,
        SampleFormat::U32 => build_typed::<u32>(device, config, channels, mixer, err_fn)?,
        SampleFormat::U64 => build_typed::<u64>(device, config, channels, mixer, err_fn)?,
        SampleFormat::F64 => build_typed::<f64>(device, config, channels, mixer, err_fn)?,
        other => return Err(InitError(format!("unsupported sample format: {other}"))),
    };

    Ok(stream)
}

fn build_typed<T>(
    device: &cpal::Device,
    config: StreamConfig,
    channels: usize,
    mut mixer: Mixer,
    err_fn: impl FnMut(cpal::Error) + Send + 'static,
) -> Result<cpal::Stream, InitError>
where
    T: SizedSample + FromSample<f32>,
{
    let stream = device
        .build_output_stream(
            config,
            move |output: &mut [T], _| {
                mixer.process_commands();
                mixer.render(output, channels);
            },
            err_fn,
            None,
        )
        .map_err(|e| InitError(format!("build_output_stream: {e}")))?;
    Ok(stream)
}
