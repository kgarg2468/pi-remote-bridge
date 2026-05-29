#!/usr/bin/env bash
set -euo pipefail

echo "This will disable SSH password authentication."
echo "Before continuing, verify another terminal can SSH in using your key or Tailscale SSH."
read -r -p "Type HARDEN to continue: " CONFIRM

if [[ "$CONFIRM" != "HARDEN" ]]; then
  echo "Cancelled."
  exit 1
fi

sudo install -d -m 0755 /etc/ssh/sshd_config.d
sudo tee /etc/ssh/sshd_config.d/90-pi-remote-bridge-hardening.conf >/dev/null <<'EOF'
PasswordAuthentication no
KbdInteractiveAuthentication no
PermitRootLogin no
PubkeyAuthentication yes
EOF

sudo sshd -t
sudo systemctl restart ssh || sudo systemctl restart sshd

echo "SSH hardening applied."

