# Tailscale

Pi Remote Bridge uses Tailscale to reach the Pi without opening public inbound
ports.

Join the tailnet:

```bash
bash scripts/tailscale-up.sh
```

The script prompts for an auth key if `TS_AUTH_KEY` is not already set.

Recommended setup:

- Use a preauthorized auth key for first enrollment.
- Review device key expiry in the Tailscale admin console.
- Keep Tailscale SSH enabled only if it matches your access model.
- Do not enable subnet routing for this v1 setup.

