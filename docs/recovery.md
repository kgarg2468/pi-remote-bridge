# Recovery

If the Pi is reachable:

```bash
tailscale status
ssh pi-bridge
ssh pi-bridge 'systemctl status tailscaled NetworkManager bridge-health.timer --no-pager'
ssh pi-bridge 'tail -40 /var/log/bridge-health.log'
```

On the Pi:

```bash
sudo systemctl status tailscaled --no-pager
sudo systemctl status NetworkManager --no-pager
sudo systemctl status bridge-health.timer --no-pager
journalctl -u bridge-health.service -n 100 --no-pager
nmcli connection show
nmcli device status
```

If the Pi cannot be reached over Tailscale, software recovery is not possible
from off-network. Ask someone with physical access to confirm power, network,
and whether the configured Wi-Fi is available.

