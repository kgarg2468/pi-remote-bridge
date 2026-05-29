# Verification

Run these checks before leaving the Pi unattended.

## Local Machine

```bash
ssh-add -l
tailscale status
```

## Pi Base

```bash
hostnamectl
cat /etc/os-release
uname -m
ip addr show
ip route
```

Expected:

- Hostname matches `HOSTNAME_TARGET`.
- OS is Raspberry Pi OS or a compatible Debian-family system.
- Architecture matches your Pi image.

## Services

```bash
sudo systemctl is-active ssh tailscaled NetworkManager bridge-health.timer
sudo systemctl is-enabled tailscaled bridge-health.timer
```

## Tailscale

```bash
tailscale status
tailscale ip -4
```

Expected:

- The Pi appears in your tailnet.
- Tailscale SSH is configured as intended.
- Device key expiry matches your operational needs.

## Bridge Health

```bash
sudo bridge-health-check
tail -40 /var/log/bridge-health.log
```

Expected:

- Internet reachability succeeds.
- Each configured target in `TARGET_HOSTS` is reported as reachable or not
  reachable.

## SSH Path

```bash
ssh pi-bridge
ssh internal-host
```

Expected:

- The first command reaches the Pi over Tailscale.
- The second command reaches the private host through `ProxyJump`.

