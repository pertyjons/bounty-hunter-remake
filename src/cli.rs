//! Command-line argument parsing.
//!
//! Parsed twice: once from `window_conf()` (window size / fullscreen, before
//! macroquad creates the window) and once from `run()` (audio device override).
//! Keeping the parser dependency-free keeps startup cheap and avoids pulling
//! in `clap` just for a handful of flags.

use std::env;
use std::process;

use cpal::traits::{DeviceTrait, HostTrait};

#[derive(Debug, Clone, Default)]
pub(crate) struct CliArgs {
    pub(crate) width: Option<u32>,
    pub(crate) height: Option<u32>,
    pub(crate) fullscreen: bool,
    pub(crate) audio_device: Option<String>,
}

pub(crate) fn parse() -> CliArgs {
    let mut out = CliArgs::default();
    let mut iter = env::args().skip(1);

    while let Some(arg) = iter.next() {
        match arg.as_str() {
            "-h" | "--help" => {
                print_help();
                process::exit(0);
            }
            "--fullscreen" => out.fullscreen = true,
            "--width" => match iter.next().and_then(|s| s.parse::<u32>().ok()) {
                Some(w) if w > 0 => out.width = Some(w),
                _ => fail("--width expects a positive integer"),
            },
            "--height" => match iter.next().and_then(|s| s.parse::<u32>().ok()) {
                Some(h) if h > 0 => out.height = Some(h),
                _ => fail("--height expects a positive integer"),
            },
            "--size" => match iter.next() {
                Some(s) => match parse_size(&s) {
                    Some((w, h)) => {
                        out.width = Some(w);
                        out.height = Some(h);
                    }
                    None => fail("--size expects WxH (e.g. 1280x800)"),
                },
                None => fail("--size expects WxH (e.g. 1280x800)"),
            },
            "--audio-device" => match iter.next() {
                Some(name) if !name.is_empty() => out.audio_device = Some(name),
                _ => fail("--audio-device expects a device name"),
            },
            "--list-audio-devices" => {
                list_audio_devices();
                process::exit(0);
            }
            other => fail(&format!("unknown argument: {other}")),
        }
    }

    out
}

fn parse_size(s: &str) -> Option<(u32, u32)> {
    let (w, h) = s
        .split_once(['x', 'X', '*'])
        .or_else(|| s.split_once(','))?;
    let w: u32 = w.parse().ok()?;
    let h: u32 = h.parse().ok()?;
    (w > 0 && h > 0).then_some((w, h))
}

fn fail(msg: &str) -> ! {
    eprintln!("error: {msg}");
    eprintln!();
    print_help();
    process::exit(2);
}

fn print_help() {
    println!("Bounty Hunter Remake");
    println!();
    println!("Usage: bounty-hunter [OPTIONS]");
    println!();
    println!("Options:");
    println!("  --width <N>             Window width in pixels");
    println!("  --height <N>            Window height in pixels");
    println!("  --size <WxH>            Window size (e.g. 1280x800)");
    println!("  --fullscreen            Start in fullscreen mode");
    println!("  --audio-device <NAME|INDEX>");
    println!("                          Override the default audio output device.");
    println!("                          Accepts a numeric index from --list-audio-devices");
    println!("                          or a case-insensitive (substring) name match.");
    println!("  --list-audio-devices    List available audio output devices and exit");
    println!("  -h, --help              Show this help and exit");
}

fn list_audio_devices() {
    print_pipewire_sinks();

    let host = cpal::default_host();
    let default_name: Option<String> = host
        .default_output_device()
        .and_then(|d| d.description().ok())
        .map(|desc| desc.name().to_string());

    println!("Available audio output devices:");
    println!("(select with --audio-device <NAME> or --audio-device <INDEX>)");
    println!();

    match host.output_devices() {
        Ok(devices) => {
            let mut any = false;
            for (idx, d) in devices.enumerate() {
                any = true;
                let Ok(desc) = d.description() else {
                    println!("  [{idx:>2}] <unreadable device>");
                    continue;
                };

                let name = desc.name();
                let is_default = default_name.as_deref() == Some(name);

                let mut tags: Vec<String> = Vec::new();
                if is_default {
                    tags.push("default".into());
                }
                if desc.interface_type() != cpal::InterfaceType::Unknown {
                    tags.push(desc.interface_type().to_string());
                }
                if desc.device_type() != cpal::DeviceType::Unknown {
                    tags.push(desc.device_type().to_string());
                }
                if let Some(mfr) = desc.manufacturer() {
                    tags.push(mfr.to_string());
                }

                let tag_str = if tags.is_empty() {
                    String::new()
                } else {
                    format!("  [{}]", tags.join(" · "))
                };

                println!("  [{idx:>2}] {name}{tag_str}");
                // Note: probing `default_output_config()` here would make the
                // ALSA backend spam stderr for every device that doesn't
                // support the default query — skip it.
            }
            if !any {
                println!("  (none)");
            }
        }
        Err(e) => eprintln!("failed to enumerate audio devices: {e}"),
    }

    #[cfg(target_os = "linux")]
    {
        println!();
        println!("Note: on Linux the cpal ALSA backend does not report interface type");
        println!("      (Bluetooth / HDMI / USB / ...). Bluetooth sinks are typically");
        println!("      only reachable through PipeWire — pick \"PipeWire Sound Server\"");
        println!("      or \"Default Audio Device\" and route via PipeWire (wpctl/pavucontrol).");
    }
}

/// Best-effort: surface PipeWire / PulseAudio sinks (which *do* distinguish
/// Bluetooth / HDMI / analog) by shelling out to `pactl`. Silent if pactl
/// is not installed or returns an error — purely informational.
fn print_pipewire_sinks() {
    use std::process::Command;

    let Ok(out) = Command::new("pactl")
        .args(["list", "short", "sinks"])
        .output()
    else {
        return;
    };
    if !out.status.success() {
        return;
    }
    let text = String::from_utf8_lossy(&out.stdout);
    let trimmed = text.trim();
    if trimmed.is_empty() {
        return;
    }

    println!("PipeWire / PulseAudio sinks (via `pactl list short sinks`):");
    for line in trimmed.lines() {
        let fields: Vec<&str> = line.split('\t').collect();
        let name = fields.get(1).unwrap_or(&"");
        let hint = if name.contains("bluez") {
            " [Bluetooth]"
        } else if name.contains("hdmi") {
            " [HDMI]"
        } else if name.contains("usb") {
            " [USB]"
        } else if name.contains("analog") {
            " [Analog]"
        } else {
            ""
        };
        println!("  {name}{hint}");
    }
    println!();
}
