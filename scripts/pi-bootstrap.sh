#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
if [[ -f "$REPO_DIR/config/bridge.env" ]]; then
  set -a
  # shellcheck disable=SC1091
  source "$REPO_DIR/config/bridge.env"
  set +a
fi

if [[ "$(id -u)" -eq 0 ]]; then
  echo "Run as the normal Pi user, not root." >&2
  exit 1
fi

if ! command -v sudo >/dev/null 2>&1; then
  echo "sudo is required." >&2
  exit 1
fi

PI_USER="${USER}"
HOSTNAME_TARGET="${HOSTNAME_TARGET:-pi-bridge}"

echo "==> Setting hostname"
sudo hostnamectl set-hostname "$HOSTNAME_TARGET"

echo "==> Updating package metadata"
sudo apt-get update

echo "==> Installing base tools"
sudo DEBIAN_FRONTEND=noninteractive apt-get install -y \
  ca-certificates \
  curl \
  fail2ban \
  git \
  jq \
  logrotate \
  network-manager \
  openssh-server \
  python3-systemd \
  rsync \
  tmux \
  unattended-upgrades \
  ufw

echo "==> Configuring fail2ban for journald SSH logs"
sudo install -d -m 0755 /etc/fail2ban/jail.d
sudo tee /etc/fail2ban/jail.d/99-sshd-systemd.conf >/dev/null <<'EOF'
[sshd]
enabled = true
backend = systemd
EOF
sudo systemctl enable --now fail2ban

echo "==> Installing Tailscale"
if ! command -v tailscale >/dev/null 2>&1; then
  curl -fsSL https://tailscale.com/install.sh | sh
fi
sudo systemctl enable --now tailscaled

echo "==> Configuring unattended security upgrades"
sudo dpkg-reconfigure -f noninteractive unattended-upgrades

echo "==> Installing bridge health check"
sudo install -d -m 0755 /etc/pi-remote-bridge
if [[ ! -f /etc/pi-remote-bridge/bridge.env ]]; then
  sudo tee /etc/pi-remote-bridge/bridge.env >/dev/null <<EOF
HOSTNAME_TARGET=${HOSTNAME_TARGET}
TAILSCALE_HOSTNAME=${TAILSCALE_HOSTNAME:-$HOSTNAME_TARGET}
TARGET_HOSTS=${TARGET_HOSTS:-}
EOF
  sudo chmod 0644 /etc/pi-remote-bridge/bridge.env
fi
sudo install -m 0755 "$REPO_DIR/scripts/bridge-health-check" /usr/local/bin/bridge-health-check
sudo install -m 0644 "$REPO_DIR/systemd/bridge-health.service" /etc/systemd/system/bridge-health.service
sudo install -m 0644 "$REPO_DIR/systemd/bridge-health.timer" /etc/systemd/system/bridge-health.timer
sudo systemctl daemon-reload
sudo systemctl enable --now bridge-health.timer

echo "==> Configuring firewall"
sudo ufw --force reset
sudo ufw default deny incoming
sudo ufw default allow outgoing
sudo ufw allow in on tailscale0 to any port 22 proto tcp
sudo ufw --force enable

echo "==> Preparing scoped sudoers for maintenance commands"
sudo install -d -m 0755 /etc/sudoers.d
sudo tee /etc/sudoers.d/90-pi-remote-bridge-maintenance >/dev/null <<EOF
${PI_USER} ALL=(root) NOPASSWD: /bin/systemctl status *, /bin/systemctl restart tailscaled, /bin/systemctl restart NetworkManager, /bin/systemctl reboot, /usr/bin/journalctl *, /usr/bin/apt-get update, /usr/bin/apt-get install *, /usr/bin/apt-get upgrade *, /usr/bin/nmcli *, /usr/local/bin/bridge-health-check
EOF
sudo chmod 0440 /etc/sudoers.d/90-pi-remote-bridge-maintenance
sudo visudo -cf /etc/sudoers.d/90-pi-remote-bridge-maintenance

echo "==> Leaving SSH password auth unchanged until Tailscale and key login are verified"
echo "Next:"
echo "  1. Join Tailscale with scripts/tailscale-up.sh"
echo "  2. Verify SSH key and Tailscale access"
echo "  3. Run scripts/harden-ssh.sh"
