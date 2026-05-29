# Hardening

`scripts/pi-bootstrap.sh` installs a conservative baseline:

- OpenSSH server
- Tailscale
- NetworkManager
- UFW firewall
- fail2ban
- unattended upgrades
- bridge health timer

After Tailscale and key-based SSH are verified, run:

```bash
bash scripts/harden-ssh.sh
```

That script disables password and keyboard-interactive SSH login, disables root
SSH login, validates SSH configuration, and restarts the SSH service.

