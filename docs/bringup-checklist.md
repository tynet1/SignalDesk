# Bring-up Checklist

## Phase 1: Control plane

1. Install base packages, user, paths, and udev rules:

```bash
sudo bash scripts/install_debian.sh
```

2. Download SDRTrunk release:

```bash
sudo bash scripts/download_sdrtrunk.sh
```

3. Set VNC password:

```bash
sudo bash scripts/set_vnc_password.sh
```

4. Install and start services:

```bash
sudo bash scripts/install_systemd_units.sh
```

5. Validate services:

```bash
systemctl --no-pager --full status \
  signaldesk-xvfb.service signaldesk-fluxbox.service \
  signaldesk-x11vnc.service signaldesk-novnc.service \
  signaldesk-sdrtrunk.service signaldesk-playlist-backup.timer
```

6. Access the SignalDesk landing page over Tailscale:
   - Browse to `http://<tailscale-ip>:6080`
   - Confirm the SignalDesk page loads and the **Connect to SDRTrunk** button opens the VNC session

## Phase 2: RTL-SDR and radio setup

1. Assign EEPROM serial numbers to dongles (requires both plugged in):

```bash
sudo bash scripts/setup_rtl_serial.sh
```

   Unplug and re-plug all dongles after this step.

2. Verify dongle visibility and serial assignment:

```bash
bash scripts/check_rtl_sdr.sh
```

   Expected: both dongles listed with serials `00000001` (control) and `00000002` (voice).

3. Import systems from RadioReference (requires premium account):
   - In SDRTrunk: **View › RadioReference** → log in → browse to your county → Import
   - See `docs/radioreference-setup.md` for details and the known login-bug workaround

4. Configure tuner assignment in Playlist Editor:
   - Control channel → Preferred Tuner: `00000001`
   - Voice/traffic channels → Preferred Tuner: `00000002`
   - See `docs/dual-sdr-setup.md`

5. Add any analog NBFM channels:
   - Playlist Editor → Add Channel → Decoder: NBFM → enter frequency
   - See `docs/radioreference-setup.md`

6. Validate at least one trunked talkgroup decodes cleanly.
7. Watch CPU and memory while decoding.

## Phase 3: Audio/status web path

1. Configure one SDRTrunk streaming output destination.
2. Validate browser playback for one talkgroup.
3. Expand alias/talkgroup coverage incrementally.
4. Verify daily playlist backup timer is firing:

```bash
systemctl list-timers signaldesk-playlist-backup.timer
journalctl -u signaldesk-playlist-backup.service -n 20
```

## Troubleshooting logs

```bash
journalctl -u signaldesk-xvfb -u signaldesk-fluxbox -u signaldesk-x11vnc \
           -u signaldesk-novnc -u signaldesk-sdrtrunk -f
```

## Acceptance criteria

- Services auto-start on reboot
- noVNC landing page and VNC session accessible on Tailscale
- SDRTrunk recovers after process crash
- Both RTL-SDR dongles show correct serials
- At least one trunked talkgroup decodes continuously
- Daily playlist backup runs and backups appear in `/var/lib/signaldesk/playlist-backups/`
