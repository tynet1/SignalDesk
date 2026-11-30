#!/usr/bin/env bash
set -euo pipefail

if [[ "${EUID}" -ne 0 ]]; then
  echo "Run as root: sudo bash scripts/install_systemd_units.sh"
  exit 1
fi

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
INSTALL_DIR="${SIGNALDESK_INSTALL_DIR:-/opt/signaldesk}"
SIGNALDESK_USER="${SIGNALDESK_USER:-signaldesk}"

if ! id -u "${SIGNALDESK_USER}" >/dev/null 2>&1; then
  echo "Error: user '${SIGNALDESK_USER}' not found. Run install_debian.sh first."
  exit 1
fi

if [[ ! -f /etc/signaldesk/vnc.pass ]]; then
  echo "Error: /etc/signaldesk/vnc.pass not found. Run install_debian.sh first."
  exit 1
fi

echo "[1/4] Installing runtime scripts..."
install -d -m 0755 -o root -g root "${INSTALL_DIR}/scripts"
install -m 0755 -o root -g root "${REPO_DIR}/scripts/sdrtrunk-launch.sh"  "${INSTALL_DIR}/scripts/sdrtrunk-launch.sh"
install -m 0755 -o root -g root "${REPO_DIR}/scripts/backup_playlist.sh"  "${INSTALL_DIR}/scripts/backup_playlist.sh"

echo "[2/4] Setting up noVNC web root..."
install -d -m 0755 -o root -g root "${INSTALL_DIR}/web"
install -m 0644 -o root -g root "${REPO_DIR}/deploy/novnc/index.html" "${INSTALL_DIR}/web/index.html"
# Symlink noVNC assets into our web root so vnc.html and core/ are available
for item in /usr/share/novnc/*/; do
  ln -sfn "${item}" "${INSTALL_DIR}/web/$(basename "${item}")"
done
for f in vnc.html app.html favicon.ico; do
  [[ -f "/usr/share/novnc/${f}" ]] && ln -sf "/usr/share/novnc/${f}" "${INSTALL_DIR}/web/${f}" || true
done

echo "[3/4] Installing systemd units..."
install -m 0644 -o root -g root "${REPO_DIR}"/deploy/systemd/signaldesk-*.service /etc/systemd/system/
install -m 0644 -o root -g root "${REPO_DIR}"/deploy/systemd/signaldesk-playlist-backup.timer /etc/systemd/system/
systemctl daemon-reload

echo "[4/4] Enabling services and timers..."
systemctl enable --now signaldesk-xvfb.service
systemctl enable --now signaldesk-fluxbox.service
systemctl enable --now signaldesk-x11vnc.service
systemctl enable --now signaldesk-novnc.service
systemctl enable --now signaldesk-sdrtrunk.service
systemctl enable --now signaldesk-playlist-backup.timer

echo "SignalDesk services installed and started."
