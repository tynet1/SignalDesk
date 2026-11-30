#!/usr/bin/env bash
set -euo pipefail

if [[ "${EUID}" -ne 0 ]]; then
  echo "Run as root: sudo bash scripts/setup_rtl_serial.sh"
  exit 1
fi

if ! command -v rtl_eeprom >/dev/null 2>&1; then
  echo "rtl_eeprom not found. Install rtl-sdr: sudo apt-get install rtl-sdr"
  exit 1
fi

SERIAL_CONTROL="${SERIAL_CONTROL:-00000001}"
SERIAL_VOICE="${SERIAL_VOICE:-00000002}"

echo "Detecting RTL-SDR dongles via USB..."
USB_COUNT=$(lsusb | grep -Ec '0bda:2838|0bda:2832|0bda:2831|1f4d:b803|1b80:d3a4' || true)

if [[ "${USB_COUNT}" -eq 0 ]]; then
  echo "No RTL-SDR dongles detected. Plug them in and re-run."
  exit 1
fi

echo "USB scan: ${USB_COUNT} RTL-SDR dongle(s) visible."
echo

# Read current EEPROM serials
echo "Current EEPROM serials:"
for i in 0 1; do
  OUTPUT=$(rtl_eeprom -d "${i}" 2>&1) || break
  SERIAL=$(echo "${OUTPUT}" | awk '/Serial number:/{print $NF}')
  MFR=$(echo "${OUTPUT}" | awk '/Manufacturer:/{print $NF}')
  PRODUCT=$(echo "${OUTPUT}" | awk '/Product:/{print $NF}')
  echo "  Dongle ${i}: serial='${SERIAL:-<unset>}'  mfr=${MFR:-?}  product=${PRODUCT:-?}"
done
echo

if [[ "${USB_COUNT}" -lt 2 ]]; then
  echo "WARNING: Only 1 dongle detected."
  echo "Dual-tuner trunking requires 2 dongles:"
  echo "  - Dongle 0 (serial ${SERIAL_CONTROL}): locks to trunked control channel"
  echo "  - Dongle 1 (serial ${SERIAL_VOICE}):   hops to follow active voice calls"
  echo
  echo "You can still assign a serial to the single dongle and add a second later."
  echo
fi

echo "Will assign:"
echo "  Dongle 0 → serial ${SERIAL_CONTROL}  (control channel)"
if [[ "${USB_COUNT}" -ge 2 ]]; then
  echo "  Dongle 1 → serial ${SERIAL_VOICE}  (voice/hopper)"
fi
echo
read -rp "Proceed? [y/N] " CONFIRM
if [[ "${CONFIRM,,}" != "y" ]]; then
  echo "Aborted."
  exit 0
fi

echo
echo "Writing serial ${SERIAL_CONTROL} to dongle 0..."
rtl_eeprom -d 0 -s "${SERIAL_CONTROL}"

if [[ "${USB_COUNT}" -ge 2 ]]; then
  echo "Writing serial ${SERIAL_VOICE} to dongle 1..."
  rtl_eeprom -d 1 -s "${SERIAL_VOICE}"
fi

echo
echo "Done. IMPORTANT: unplug and re-plug all RTL-SDR dongles for serials to take effect."
echo
echo "After re-plugging, verify with: bash scripts/check_rtl_sdr.sh"
echo
echo "In SDRTrunk Playlist Editor (via noVNC):"
echo "  View → Preferences → Tuner"
echo "  Tuner '${SERIAL_CONTROL}' → assign as the trunked control channel decoder"
echo "  Tuner '${SERIAL_VOICE}' → assign as the voice/traffic channel decoder"
echo "  See docs/dual-sdr-setup.md for step-by-step configuration."
