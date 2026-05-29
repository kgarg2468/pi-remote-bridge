#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
if [[ -f "$REPO_DIR/config/bridge.env" ]]; then
  set -a
  # shellcheck disable=SC1091
  source "$REPO_DIR/config/bridge.env"
  set +a
fi

if ! command -v nmcli >/dev/null 2>&1; then
  echo "nmcli is required. Run scripts/pi-bootstrap.sh first." >&2
  exit 1
fi

WIFI_SSID="${WIFI_SSID:-}"
WIFI_IDENTITY="${WIFI_IDENTITY:-}"
WIFI_EAP="${WIFI_EAP:-peap}"
WIFI_PHASE2_AUTH="${WIFI_PHASE2_AUTH:-mschapv2}"
WIFI_SYSTEM_CA_CERTS="${WIFI_SYSTEM_CA_CERTS:-true}"

if [[ -z "$WIFI_SSID" ]]; then
  read -r -p "Enterprise Wi-Fi SSID: " WIFI_SSID
fi

if [[ -z "$WIFI_IDENTITY" ]]; then
  read -r -p "Enterprise Wi-Fi identity: " WIFI_IDENTITY
fi

WIFI_CONNECTION_NAME="${WIFI_CONNECTION_NAME:-$WIFI_SSID}"
read -r -s -p "Enterprise Wi-Fi password for ${WIFI_IDENTITY}: " WIFI_PASSWORD
echo

sudo nmcli connection delete "$WIFI_CONNECTION_NAME" >/dev/null 2>&1 || true
sudo nmcli connection add \
  type wifi \
  ifname wlan0 \
  con-name "$WIFI_CONNECTION_NAME" \
  ssid "$WIFI_SSID"

sudo nmcli connection modify "$WIFI_CONNECTION_NAME" \
  connection.autoconnect yes \
  connection.autoconnect-priority 100 \
  802-11-wireless.mode infrastructure \
  802-11-wireless-security.key-mgmt wpa-eap \
  802-1x.eap "$WIFI_EAP" \
  802-1x.phase2-auth "$WIFI_PHASE2_AUTH" \
  802-1x.identity "$WIFI_IDENTITY" \
  802-1x.password "$WIFI_PASSWORD" \
  802-1x.system-ca-certs "$WIFI_SYSTEM_CA_CERTS"

unset WIFI_PASSWORD

echo "==> Connecting to ${WIFI_CONNECTION_NAME}"
sudo nmcli connection up "$WIFI_CONNECTION_NAME"

echo "==> Network state"
nmcli device status
ip route

