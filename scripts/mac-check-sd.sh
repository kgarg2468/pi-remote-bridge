#!/usr/bin/env bash
set -euo pipefail

DISK="${1:-${DISK:-}}"

if [[ -z "$DISK" || "$DISK" == "/dev/diskN" ]]; then
  echo "Usage: bash scripts/mac-check-sd.sh /dev/diskN" >&2
  exit 1
fi

diskutil list "$DISK"
diskutil info "$DISK"

echo
echo "Confirm this is the removable SD card before flashing."
echo "The flash script will ask you to type FLASH-${DISK##*/} before erasing it."

