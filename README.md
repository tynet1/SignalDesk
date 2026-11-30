# SignalDesk

SignalDesk is a Debian-first deployment blueprint for running SDRTrunk headless with:

- Browser-accessible control via noVNC (custom landing page at port 6080)
- RadioReference.com integration for importing trunked systems (requires premium account)
- Dual RTL-SDR support — one dongle locked to control channel, one hopping voice calls
- Analog NBFM channel decoding alongside digital/trunked systems
- Automatic daily playlist backup with 14-day retention
- Local-only/Tailscale-only network exposure

## What this repo gives you

- `scripts/install_debian.sh`: installs packages, creates service user/paths, installs udev rules
- `scripts/download_sdrtrunk.sh`: fetches and unpacks a pinned SDRTrunk release
- `scripts/setup_rtl_serial.sh`: assigns EEPROM serial numbers to RTL-SDR dongles for predictable dual-dongle use
- `scripts/sdrtrunk-launch.sh`: stable launch wrapper for SDRTrunk on virtual display
- `scripts/backup_playlist.sh`: backs up and restores the SDRTrunk playlist XML
- `scripts/set_vnc_password.sh`: set/rotate VNC password
- `scripts/check_rtl_sdr.sh`: validates RTL-SDR dongle visibility, serial assignment, and dual-dongle readiness
- `deploy/systemd/*.service`: production-friendly service units
- `deploy/systemd/signaldesk-playlist-backup.timer`: daily automatic playlist backup
- `deploy/udev/99-rtlsdr-signaldesk.rules`: udev rules for RTL-SDR plugdev access
- `deploy/novnc/index.html`: custom SignalDesk landing page served at port 6080
- `docs/`: compatibility checks, bring-up runbook, dual-SDR setup, RadioReference guide

## Quick start

1. Install base dependencies:

```bash
sudo bash scripts/install_debian.sh
```

2. Download SDRTrunk (default pinned release: `v0.6.1`):

```bash
sudo bash scripts/download_sdrtrunk.sh
```

3. Set your VNC password:

```bash
sudo bash scripts/set_vnc_password.sh
```

4. Install and start services:

```bash
sudo bash scripts/install_systemd_units.sh
```

5. Access over Tailscale:

```
http://<tailscale-ip>:6080
```

6. Validate SDR dongles:

```bash
bash scripts/check_rtl_sdr.sh
```

## Dual RTL-SDR setup

For control-channel + voice-hopping separation, plug in two dongles and run:

```bash
sudo bash scripts/setup_rtl_serial.sh
```

Then re-plug the dongles and assign tuners in the SDRTrunk Playlist Editor.
See `docs/dual-sdr-setup.md` for the full procedure.

## RadioReference

SDRTrunk has built-in RadioReference.com integration. Open SDRTrunk via noVNC,
go to **View › RadioReference**, log in with your premium account, and import by county.
See `docs/radioreference-setup.md` for details and known issues.

## Service layout

- Display: `Xvfb :99`
- VNC server: `x11vnc` on `127.0.0.1:5900` (local bridge target)
- Web VNC bridge: `websockify` + custom noVNC landing at `0.0.0.0:6080`
- SDRTrunk: runs on display `:99` under user `signaldesk`
- Playlist backup: systemd timer, runs daily

## Data paths

- Config/log base: `/var/lib/signaldesk`
- SDRTrunk playlist: `/var/lib/signaldesk/SDRTrunk/playlist/default.xml`
- Playlist backups: `/var/lib/signaldesk/playlist-backups/`
- SDRTrunk app files: `/opt/signaldesk/sdrtrunk`
- VNC password file: `/etc/signaldesk/vnc.pass`
- noVNC web root: `/opt/signaldesk/web/`

## Security baseline

- Keep noVNC and VNC on Tailscale network only.
- Do not publish ports 5900/6080 to WAN.
- Use ACLs in Tailscale to restrict client access.

## Logs

```bash
journalctl -u signaldesk-xvfb -u signaldesk-fluxbox -u signaldesk-x11vnc \
           -u signaldesk-novnc -u signaldesk-sdrtrunk -f
```

## Playlist backup / restore

Manual backup:
```bash
sudo -u signaldesk bash /opt/signaldesk/scripts/backup_playlist.sh
```

Restore latest backup:
```bash
sudo -u signaldesk bash /opt/signaldesk/scripts/backup_playlist.sh restore
```
