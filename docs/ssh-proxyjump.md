# SSH ProxyJump

The bridge pattern keeps private host credentials on your laptop:

```text
laptop -> Tailscale -> pi-bridge -> SSH -> private host
```

Example:

```sshconfig
Host pi-bridge
    HostName pi-bridge.example-tailnet.ts.net
    User pi
    IdentitiesOnly yes
    IdentityFile ~/.ssh/id_ed25519

Host internal-host
    HostName server.internal
    User your-user
    ProxyJump pi-bridge
    IdentitiesOnly yes
    IdentityFile ~/.ssh/id_ed25519
    ServerAliveInterval 30
    ServerAliveCountMax 4
```

Test the bridge:

```bash
ssh pi-bridge
ssh internal-host
```

