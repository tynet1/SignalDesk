#!/usr/bin/env bash
set -euo pipefail

SERIAL_CONTROL="${SERIAL_CONTROL:-00000001}"
SERIAL_VOICE="${SERIAL_VOICE:-00000002}"

if ! command -v rtl_test >/dev/null 2>&1; then
  echo "rtl_test not found. Install rtl-sdr first."
  exit 1
fi

echo "=== USB scan ==="
lsusb | grep -Ei '0bda:2838|0bda:2832|0bda:2831|1f4d:b803|1b80:d3a4' \
  || echo "  (no RTL-SDR USB devices visible)"
echo

echo "=== RTL-SDR device listing ==="
# rtl_test prints device list immediately; cap output before the RF test noise
LISTING=$(timeout 3 rtl_test 2>&1 | head -30 || true)

if [[ -z "${LISTING}" ]]; then
  echo "  (no output — device may be in use by SDRTrunk or not present)"
  exit 0
fi

echo "${LISTING}" | grep -E "^(Found|  [0-9]+:)" || echo "  (could not parse device list)"
echo

DEVICE_COUNT=$(echo "${LISTING}" | awk '/^Found [0-9]+ device/{print $2}' | head -1 || echo "0")
echo "Devices found: ${DEVICE_COUNT}"

if [[ "${DEVICE_COUNT:-0}" -eq 0 ]]; then
  echo "No devices detected. Check USB connection and kernel module blacklist."
  exit 1
fi

echo

# Check serial number assignment
echo "=== Serial number check ==="
S0=$(echo "${LISTING}" | awk '/^  0:/{match($0,/SN: ([^ ]+)/,a); print a[1]}')
S1=$(echo "${LISTING}" | awk '/^  1:/{match($0,/SN: ([^ ]+)/,a); print a[1]}')

SERIALS_OK=true

if [[ "${DEVICE_COUNT:-0}" -ge 1 ]]; then
  if [[ "${S0}" == "${SERIAL_CONTROL}" ]]; then
    echo "  Dongle 0: serial=${S0}  [control channel — OK]"
  else
    echo "  Dongle 0: serial='${S0:-<unset>}'  [expected ${SERIAL_CONTROL} — run setup_rtl_serial.sh]"
    SERIALS_OK=false
  fi
fi

if [[ "${DEVICE_COUNT:-0}" -ge 2 ]]; then
  if [[ "${S1}" == "${SERIAL_VOICE}" ]]; then
    echo "  Dongle 1: serial=${S1}  [voice/hopper — OK]"
  else
    echo "  Dongle 1: serial='${S1:-<unset>}'  [expected ${SERIAL_VOICE} — run setup_rtl_serial.sh]"
    SERIALS_OK=false
  fi
else
  echo "  Dongle 1: not present — single-dongle mode only"
fi

echo

if [[ "${DEVICE_COUNT:-0}" -ge 2 ]] && [[ "${SERIALS_OK}" == "true" ]]; then
  echo "Dual-dongle ready. Both serials match expected values."
elif [[ "${DEVICE_COUNT:-0}" -ge 2 ]]; then
  echo "Dual-dongle capable but serials need assignment."
  echo "Run: sudo bash scripts/setup_rtl_serial.sh"
else
  echo "Single-dongle mode. Add a second dongle for control+voice channel separation."
fi
