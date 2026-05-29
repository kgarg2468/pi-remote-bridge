# Security

Pi Remote Bridge is designed around a conservative SSH jump-host model.

## Defaults

- The Pi accepts SSH only from Tailscale and optional direct recovery links.
- UFW denies unsolicited inbound traffic by default.
- Password SSH login can be disabled with `scripts/harden-ssh.sh`.
- The Pi does not store SSH private keys for downstream hosts.
- The health check only tests outbound reachability.

## Tailscale

Use a short-lived, preauthorized auth key for first setup. After enrollment,
review the device in the Tailscale admin console and choose whether key expiry
should remain enabled.

Do not paste auth keys into config files or commit them to Git.

## Private Hosts

Keep private host credentials on your laptop. The Pi should be a transport hop,
not a credential store.

Prefer this pattern:

```text
laptop private key -> pi-bridge -> private host
```

Avoid copying reusable private keys to the Pi.

## Network Policy

Only run this where you are allowed to attach and remotely access your own
device. Some networks restrict unattended devices or remote access tools.

## Reporting Issues

If you find a security issue, open a private advisory or contact the maintainer
directly. Do not publish exploit details before a fix is available.

