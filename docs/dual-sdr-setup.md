# Dual RTL-SDR Setup

Two RTL-SDR dongles let SDRTrunk separate concerns:

- **Dongle 00000001 (control)** — stays locked to the trunked system's control channel and decodes the call grant stream
- **Dongle 00000002 (voice)** — retunes on demand to follow active voice calls as SDRTrunk grants them

A single dongle can only cover ~2.4 MHz at once; two dongles eliminate competition between control-channel monitoring and voice decoding.

## Step 1 — Assign EEPROM serials

Plug in both dongles, then run:

```bash
sudo bash scripts/setup_rtl_serial.sh
```

The script reads current serials, confirms the assignment with you, then writes `00000001` and `00000002` to each dongle's EEPROM via `rtl_eeprom`. **Unplug and re-plug both dongles after it finishes** — the kernel needs to re-enumerate them for the new serials to be visible.

Verify:

```bash
bash scripts/check_rtl_sdr.sh
```

Expected output includes `serial=00000001 [control channel — OK]` and `serial=00000002 [voice/hopper — OK]`.

## Step 2 — Assign tuners in SDRTrunk Playlist Editor

Open SDRTrunk via noVNC (`http://<tailscale-ip>:6080`), then:

1. Open **View › Playlist Editor**
2. Select your trunked system in the left panel
3. For the **Control Channel** entry:
   - Click the channel → open **Channel Editor**
   - Under **Source Config**, set **Preferred Tuner** to `00000001`
4. For each **Traffic Channel** (voice) entry, set **Preferred Tuner** to `00000002`
5. Save and apply

SDRTrunk will now route control-channel decode to dongle `00000001` and use dongle `00000002` exclusively for voice channel hopping.

## Step 3 — Verify decode

Watch the SDRTrunk channel panel. The control channel should show a continuous green decode bar. When a call is granted, the voice channel should retune and show audio activity on dongle `00000002`.

## Pitfalls

**Dongle order shifts after reboot**
Serials are stored in the EEPROM — they survive reboots and USB re-enumeration regardless of which port you plug into.

**Only one dongle shows up**
Check the kernel module blacklist:
```bash
cat /etc/modprobe.d/blacklist-rtl-sdr.conf
```
Both `dvb_usb_rtl28xxu` and `rtl2832` must be listed. If a dongle was plugged in before the blacklist was applied, run `modprobe -r dvb_usb_rtl28xxu` and re-plug.

**SDRTrunk shows tuner as `Generic RTL2832U` instead of serial**
The dongle was not re-plugged after `setup_rtl_serial.sh`. Unplug, wait 2 seconds, re-plug.

**Wide-area system needs more than 2 dongles**
If the trunked system spans more than ~2 MHz of spectrum, add additional dongles. Run `setup_rtl_serial.sh` with `SERIAL_VOICE` overrides (`SERIAL_VOICE=00000003 sudo bash scripts/setup_rtl_serial.sh`) and assign them in the Playlist Editor.
