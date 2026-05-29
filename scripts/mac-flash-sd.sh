#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
if [[ -f "$REPO_DIR/config/bridge.env" ]]; then
  set -a
  # shellcheck disable=SC1091
  source "$REPO_DIR/config/bridge.env"
  set +a
fi

DISK="${DISK:-/dev/diskN}"
HOSTNAME_TARGET="${HOSTNAME_TARGET:-pi-bridge}"
PI_USER="${PI_USER:-pi}"
SSH_PUBKEY="${SSH_PUBKEY:-$HOME/.ssh/id_ed25519.pub}"
IMAGE="${IMAGE:-downloads/raspios-lite-arm64.img.xz}"
IMAGE_COMPRESSED_SHA256="${IMAGE_COMPRESSED_SHA256:-}"
IMAGE_WRITE_SHA256="${IMAGE_WRITE_SHA256:-}"
RPI_IMAGER="${RPI_IMAGER:-/Applications/Raspberry Pi Imager.app/Contents/MacOS/rpi-imager}"
TIMEZONE="${TIMEZONE:-Etc/UTC}"
LOCALE="${LOCALE:-en_US.UTF-8}"

yaml_dq() {
  perl -0pe 's/\\/\\\\/g; s/"/\\"/g; s/\n/\\n/g' <<<"$1"
}

require_file() {
  local file="$1"
  if [[ ! -f "$file" ]]; then
    echo "Missing required file: $file" >&2
    exit 1
  fi
}

if [[ "$DISK" == "/dev/diskN" ]]; then
  echo "Set DISK to the SD card path, for example: DISK=/dev/disk4" >&2
  exit 1
fi

require_file "$RPI_IMAGER"
require_file "$SSH_PUBKEY"
require_file "$REPO_DIR/$IMAGE"

if [[ -n "$IMAGE_COMPRESSED_SHA256" ]]; then
  echo "==> Verifying compressed image SHA256"
  actual_sha="$(shasum -a 256 "$REPO_DIR/$IMAGE" | awk '{print $1}')"
  if [[ "$actual_sha" != "$IMAGE_COMPRESSED_SHA256" ]]; then
    echo "Image SHA256 mismatch." >&2
    echo "expected $IMAGE_COMPRESSED_SHA256" >&2
    echo "actual   $actual_sha" >&2
    exit 1
  fi
fi

echo "==> Checking target disk"
diskutil info "$DISK"
removable="$(diskutil info "$DISK" | awk -F: '/Removable Media/ {gsub(/^ +/, "", $2); print $2; exit}')"

if [[ "$removable" != "Removable" ]]; then
  echo "Refusing to flash: $DISK is not reported as removable media." >&2
  exit 1
fi

echo
echo "This will erase and reflash $DISK:"
echo "  Image:    $REPO_DIR/$IMAGE"
echo "  Hostname: $HOSTNAME_TARGET"
echo "  User:     $PI_USER"
echo "  SSH key:  $SSH_PUBKEY"
echo
read -r -p "Type FLASH-${DISK##*/} to continue: " CONFIRM
if [[ "$CONFIRM" != "FLASH-${DISK##*/}" ]]; then
  echo "Cancelled."
  exit 1
fi

read -r -p "First-boot Wi-Fi SSID: " FIRST_BOOT_WIFI_SSID
read -r -s -p "First-boot Wi-Fi password: " FIRST_BOOT_WIFI_PASSWORD
echo
read -r -s -p "New password for ${PI_USER} on the Pi: " PI_PASSWORD
echo
read -r -s -p "Repeat Pi password: " PI_PASSWORD_REPEAT
echo

if [[ "$PI_PASSWORD" != "$PI_PASSWORD_REPEAT" ]]; then
  echo "Pi passwords did not match." >&2
  exit 1
fi

ssh_key="$(<"$SSH_PUBKEY")"
password_hash="$(openssl passwd -6 "$PI_PASSWORD")"
tmpdir="$(mktemp -d)"
trap 'rm -rf "$tmpdir"' EXIT

wifi_ssid_escaped="$(yaml_dq "$FIRST_BOOT_WIFI_SSID")"
wifi_password_escaped="$(yaml_dq "$FIRST_BOOT_WIFI_PASSWORD")"

cat >"$tmpdir/user-data" <<EOF_USERDATA
#cloud-config
hostname: ${HOSTNAME_TARGET}
manage_etc_hosts: true
timezone: ${TIMEZONE}
locale: ${LOCALE}
ssh_pwauth: false
disable_root: true
users:
  - name: ${PI_USER}
    gecos: Pi Remote Bridge User
    groups: adm,dialout,cdrom,sudo,audio,video,plugdev,games,users,input,render,netdev
    shell: /bin/bash
    lock_passwd: false
    passwd: '${password_hash}'
    sudo: ALL=(ALL) ALL
    ssh_authorized_keys:
      - ${ssh_key}
package_update: false
package_upgrade: false
EOF_USERDATA

cat >"$tmpdir/network-config" <<EOF_NETWORK
version: 2
wifis:
  wlan0:
    optional: true
    dhcp4: true
    access-points:
      "${wifi_ssid_escaped}":
        password: "${wifi_password_escaped}"
EOF_NETWORK

cat >"$tmpdir/firstrun.sh" <<EOF_FIRSTRUN
#!/bin/bash
set -e
hostnamectl set-hostname "${HOSTNAME_TARGET}"
systemctl enable ssh || true
systemctl start ssh || true
touch /boot/firmware/ssh || touch /boot/ssh || true
EOF_FIRSTRUN
chmod +x "$tmpdir/firstrun.sh"

echo "==> Flashing $DISK"
imager_args=(
  --cli
  --cloudinit-userdata "$tmpdir/user-data"
  --cloudinit-networkconfig "$tmpdir/network-config"
  --first-run-script "$tmpdir/firstrun.sh"
)

if [[ -n "$IMAGE_WRITE_SHA256" ]]; then
  imager_args+=(--sha256 "$IMAGE_WRITE_SHA256")
fi

"$RPI_IMAGER" "${imager_args[@]}" "$REPO_DIR/$IMAGE" "$DISK"

echo "Flash complete. Insert the SD card into the Pi and boot it near the first-boot Wi-Fi network."

