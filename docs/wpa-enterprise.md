# WPA/WPA2 Enterprise Wi-Fi

Some managed Wi-Fi networks use WPA/WPA2 Enterprise instead of a shared
password. This repo supports a generic NetworkManager profile for that case.

Set non-secret values in `config/bridge.env`:

```bash
WIFI_SSID=example-secure
WIFI_CONNECTION_NAME=example-secure
WIFI_IDENTITY=your-login@example.com
WIFI_EAP=peap
WIFI_PHASE2_AUTH=mschapv2
WIFI_SYSTEM_CA_CERTS=true
```

Then run:

```bash
bash scripts/configure-wifi-enterprise.sh
```

The script prompts for the Wi-Fi password and does not write it to the repo.

