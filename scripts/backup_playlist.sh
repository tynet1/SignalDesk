#!/usr/bin/env bash
set -euo pipefail

PLAYLIST_DIR="${PLAYLIST_DIR:-/var/lib/signaldesk/SDRTrunk/playlist}"
BACKUP_DIR="${BACKUP_DIR:-/var/lib/signaldesk/playlist-backups}"
PLAYLIST_FILE="${PLAYLIST_DIR}/default.xml"
KEEP="${KEEP:-14}"

mkdir -p "${BACKUP_DIR}"

# Restore mode: restore <backup-file> or restore (picks latest)
if [[ "${1:-}" == "restore" ]]; then
  TARGET="${2:-}"
  if [[ -z "${TARGET}" ]]; then
    TARGET=$(ls -t "${BACKUP_DIR}"/default.xml.*.bak 2>/dev/null | head -1 || true)
  fi
  if [[ -z "${TARGET}" ]]; then
    echo "No backups found in ${BACKUP_DIR}"
    exit 1
  fi
  if [[ ! -f "${TARGET}" ]]; then
    echo "Backup not found: ${TARGET}"
    exit 1
  fi
  echo "Restoring from ${TARGET}"
  cp "${TARGET}" "${PLAYLIST_FILE}"
  echo "Restored. Restart signaldesk-sdrtrunk.service to pick up changes."
  exit 0
fi

# Backup mode (default)
if [[ ! -f "${PLAYLIST_FILE}" ]]; then
  echo "No playlist at ${PLAYLIST_FILE} — nothing to back up yet."
  exit 0
fi

STAMP=$(date +%Y%m%d-%H%M%S)
DEST="${BACKUP_DIR}/default.xml.${STAMP}.bak"
cp "${PLAYLIST_FILE}" "${DEST}"
echo "Backed up to ${DEST}"

# Prune oldest backups beyond KEEP count
EXCESS=$(ls -t "${BACKUP_DIR}"/default.xml.*.bak 2>/dev/null | tail -n "+$((KEEP + 1))")
if [[ -n "${EXCESS}" ]]; then
  echo "${EXCESS}" | xargs rm --
  echo "Pruned old backups, keeping last ${KEEP}."
fi
