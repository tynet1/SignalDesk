# Compatibility and Pitfalls

## Known-good target

- Debian 13 (`trixie`) or newer
- SDRTrunk `v0.6.1` final
- x86_64 Linux build of SDRTrunk unless you explicitly switch archive name

## Hard requirements

- CPU architecture must match the SDRTrunk release archive (`x86_64` vs `aarch64`)
- At least 4 GB RAM (8+ GB recommended for larger systems)
- Stable USB bus for SDR dongles
- Java runtime (bundled runtime preferred)
- GTK runtime libraries for JavaFX (`libgtk-3-0` and related X11 libs)

## High-impact pitfalls

1. No X display available
- Symptom: SDRTrunk exits or JavaFX errors
- Fix: verify `signaldesk-xvfb.service` and `signaldesk-fluxbox.service` are active

2. VNC reachable but blank/black display
- Symptom: noVNC opens but no SDRTrunk window
- Fix: confirm `DISPLAY=:99` in service env and `signaldesk-sdrtrunk.service` is running

3. SDR device index shifts across reboot
- Symptom: wrong tuner assigned, decode failures
- Fix: assign EEPROM serials with `sudo bash scripts/setup_rtl_serial.sh` — SDRTrunk
  then identifies tuners by serial (`00000001` = control, `00000002` = voice) regardless
  of USB insertion order. See `docs/dual-sdr-setup.md`.

4. RTL dongle claimed by DVB kernel driver
- Symptom: dongle appears in USB list but SDR software cannot use it
- Fix: blacklist `dvb_usb_rtl28xxu`, `rtl2832`, `rtl2830`; verify with `bash scripts/check_rtl_sdr.sh`

5. Audio/status expectations mismatched
- Symptom: VNC works, but no browser-native audio/status
- Fix: configure SDRTrunk stream outputs and wire to a dedicated local web audio/status service

## Networking guidance with Tailscale

- Keep VNC and noVNC bound to localhost or Tailscale interface
- Restrict access with Tailscale ACLs
- Do not expose 5900/6080 to public interfaces
