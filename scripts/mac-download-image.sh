#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
if [[ -f "$REPO_DIR/config/bridge.env" ]]; then
  set -a
  # shellcheck disable=SC1091
  source "$REPO_DIR/config/bridge.env"
  set +a
fi

DOWNLOAD_DIR="${DOWNLOAD_DIR:-downloads}"
IMAGE_URL="${IMAGE_URL:-https://downloads.raspberrypi.com/raspios_lite_arm64_latest}"
SHA_URL="${SHA_URL:-${IMAGE_URL}.sha256}"
IMAGE_NAME="${IMAGE_NAME:-raspios-lite-arm64.img.xz}"

mkdir -p "$REPO_DIR/$DOWNLOAD_DIR"
cd "$REPO_DIR/$DOWNLOAD_DIR"

echo "==> Downloading Raspberry Pi OS Lite"
curl -fL -o "$IMAGE_NAME" "$IMAGE_URL"

echo "==> Downloading SHA256 file if available"
if curl -fL -o "${IMAGE_NAME}.sha256" "$SHA_URL"; then
  expected="$(awk '{print $1}' "${IMAGE_NAME}.sha256")"
  actual="$(shasum -a 256 "$IMAGE_NAME" | awk '{print $1}')"
  if [[ "$expected" != "$actual" ]]; then
    echo "SHA256 mismatch for $IMAGE_NAME" >&2
    echo "expected $expected" >&2
    echo "actual   $actual" >&2
    exit 1
  fi
  echo "SHA256 verified"
else
  echo "SHA256 file was not available. Verify the image manually before flashing." >&2
fi

echo "$PWD/$IMAGE_NAME"

