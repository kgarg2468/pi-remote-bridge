# First Boot

The easiest first boot path is a temporary Wi-Fi network that uses a normal
SSID and password. After you can SSH to the Pi, configure the long-term network
from inside Raspberry Pi OS.

## macOS Flash Flow

```bash
bash scripts/mac-check-sd.sh /dev/diskN
DISK=/dev/diskN bash scripts/mac-flash-sd.sh
```

The script writes:

- hostname
- user
- SSH public key
- first-boot Wi-Fi settings
- locale and time zone

If mDNS does not resolve the hostname, find the Pi IP from your router or Wi-Fi
client list:

```bash
ssh pi@<pi-ip>
```

