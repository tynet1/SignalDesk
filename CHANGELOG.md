# Changelog

## Unreleased

### Added
- **Dual RTL-SDR support**: `scripts/setup_rtl_serial.sh` burns unique EEPROM serials
  (`00000001` = control channel, `00000002` = voice/hopper) so SDRTrunk reliably
  identifies each dongle across reboots and USB re-enumerations.
- **udev rules**: `deploy/udev/99-rtlsdr-signaldesk.rules` — installed automatically
  by `install_debian.sh`; covers all common RTL2832U USB IDs.
- **Playlist persistence**: `install_debian.sh` now creates
  `/var/lib/signaldesk/SDRTrunk/playlist/` and `/var/lib/signaldesk/playlist-backups/`
  on first run so SDRTrunk's auto-save lands in the right place immediately.
- **Automatic playlist backup**: `scripts/backup_playlist.sh` with a daily systemd timer
  (`signaldesk-playlist-backup.timer`); keeps last 14 backups, supports `restore` subcommand.
- **Custom noVNC landing page**: `deploy/novnc/index.html` — served at port 6080 instead
  of the stock noVNC default; includes RadioReference, analog, dual-SDR, and backup quick
  reference. `install_systemd_units.sh` wires up `/opt/signaldesk/web/` as the web root.
- **`check_rtl_sdr.sh` upgraded**: enumerates all connected dongles, shows serial numbers,
  and reports dual-dongle readiness vs. single-dongle mode.
- **Docs**: `docs/dual-sdr-setup.md` and `docs/radioreference-setup.md` covering
  full setup procedures for both features, including the known RR login bug workaround.

### Fixed
- Startup race condition: `signaldesk-xvfb.service` now polls for the X11 socket
  before systemd marks it ready, preventing downstream services from failing on fast boots.
- All 5 systemd services now log to the journal (`StandardOutput/Error=journal`) with
  named `SyslogIdentifier` values — failures are visible via `journalctl`.

---

## Previous

### Fixed
- Added required JavaFX GTK runtime dependencies to Debian installer to fix SDRTrunk launch failure:
  `UnsupportedOperationException: Unable to load glass GTK library`.

### Added
- Added RTL-SDR host setup in installer:
  - Installs `rtl-sdr` and `libusb-1.0-0`
  - Blacklists conflicting kernel DVB modules (`dvb_usb_rtl28xxu`, `rtl2832`, `rtl2830`)
  - Adds `signaldesk` user to `plugdev`
- Added `scripts/check_rtl_sdr.sh` for quick dongle detection and `rtl_test` validation.
