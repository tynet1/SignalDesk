# RadioReference and Analog Channel Setup

## RadioReference login

SDRTrunk has a built-in RadioReference.com integration. It requires a **premium RadioReference subscription** — the free tier does not grant API access.

### Steps

1. Open SDRTrunk via noVNC (`http://<tailscale-ip>:6080`)
2. In the menu bar: **View › RadioReference**
3. Enter your RadioReference **username** and **password**, then click **Login**
4. Browse the tree: Country → State → County
5. Select the trunked system you want to import
6. Click **Import** — SDRTrunk adds the system (sites, channels, talkgroups, aliases) to your playlist
7. The playlist saves automatically on close

### Known issue — login failure

SDRTrunk v0.6.x has a known login bug (GitHub issue [#1862](https://github.com/DSheirer/sdrtrunk/issues/1862)) where authentication fails silently for some accounts. If login appears to do nothing:

- Confirm your credentials work at radioreference.com directly
- Check `journalctl -u signaldesk-sdrtrunk` for Java exceptions referencing the RR API
- The issue is tracked upstream; a workaround is to manually export a RadioReference CSV and use **File › Import** in SDRTrunk instead

### Protecting your credentials

RadioReference credentials are entered interactively in the SDRTrunk GUI and stored in SDRTrunk's own preferences file at `/var/lib/signaldesk/.java/.userPrefs/`. They are never stored by SignalDesk scripts.

---

## Analog channel setup (NBFM)

SDRTrunk decodes narrowband FM natively alongside any trunked systems.

### Adding an analog channel

1. Open **View › Playlist Editor**
2. Right-click your playlist → **Add Channel**
3. In the Channel Editor:
   - **Name**: a label for the frequency (e.g. `Fire Dispatch 154.280`)
   - **Decoder**: select **NBFM**
   - **Frequency**: enter in Hz (e.g. `154280000` for 154.280 MHz)
   - **Squelch**: start around `-60 dB` and tune to suppress noise
4. Click **Save**
5. Right-click the channel → **Start** to begin decoding

### Analog trunked systems

SDRTrunk also decodes analog trunked protocols automatically:
- **LTR / LTR-Standard** — set decoder to `LTR`
- **MPT-1327** — set decoder to `MPT-1327`
- **Passport** — set decoder to `Passport`

For these, import from RadioReference or enter the system frequencies manually in the Playlist Editor. SDRTrunk handles channel following automatically.

### Simultaneous analog + digital

Analog channels run on the same dongle allocation as digital ones. If you have two dongles, you can pin analog channels to `00000001` or `00000002` in the channel's Source Config, same as digital channels. There is no limit on the number of analog channels beyond available tuner bandwidth.
