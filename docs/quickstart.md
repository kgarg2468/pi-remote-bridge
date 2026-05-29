# Quickstart

## 1. Prepare Config

```bash
cp config/bridge.env.example config/bridge.env
```

Edit `config/bridge.env` and set:

- `HOSTNAME_TARGET`
- `PI_USER`
- `SSH_PUBKEY`
- `TARGET_HOSTS`

Do not put passwords or Tailscale auth keys in the config file.

## 2. Flash Raspberry Pi OS Lite

On macOS:

```bash
bash scripts/mac-download-image.sh
bash scripts/mac-check-sd.sh /dev/diskN
DISK=/dev/diskN bash scripts/mac-flash-sd.sh
```

The flash script asks for the first-boot Wi-Fi password and Pi password at
runtime.

## 3. Bootstrap the Pi

After the Pi boots:

```bash
ssh pi@pi-bridge.local
git clone <this-repo-url> ~/pi-remote-bridge
cd ~/pi-remote-bridge
bash scripts/pi-bootstrap.sh
```

## 4. Join Tailscale

```bash
bash scripts/tailscale-up.sh
```

## 5. Configure Wi-Fi

For normal SSID/password Wi-Fi:

```bash
bash scripts/configure-wifi-home.sh
```

For WPA/WPA2 Enterprise:

```bash
bash scripts/configure-wifi-enterprise.sh
```

## 6. Harden SSH

Open a second terminal and confirm key-based or Tailscale SSH works. Then run:

```bash
bash scripts/harden-ssh.sh
```

## 7. Use ProxyJump

Copy `docs/ssh-config.example` into your local `~/.ssh/config` and edit the
hostnames. Then connect with:

```bash
ssh internal-host
```

