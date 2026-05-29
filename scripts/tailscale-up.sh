#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
if [[ -f "$REPO_DIR/config/bridge.env" ]]; then
  set -a
  # shellcheck disable=SC1091
  source "$REPO_DIR/config/bridge.env"
  set +a
fi

TAILSCALE_HOSTNAME="${TAILSCALE_HOSTNAME:-${HOSTNAME_TARGET:-pi-bridge}}"

if [[ -z "${TS_AUTH_KEY:-}" ]]; then
  read -r -s -p "Tailscale auth key: " TS_AUTH_KEY
  echo
fi

sudo tailscale up --ssh --hostname="$TAILSCALE_HOSTNAME" --auth-key="$TS_AUTH_KEY"
unset TS_AUTH_KEY

tailscale status
tailscale ip -4

echo "Review device key expiry for ${TAILSCALE_HOSTNAME} in the Tailscale admin console."

