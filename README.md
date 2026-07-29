# Replit Ubuntu VNC

Turn your Replit environment into a lightweight remote VPS with Chrome browser, VNC remote desktop, and Tailscale VPN.

## Features

- **Chrome Browser** – Fullscreen kiosk mode via VNC
- **VNC Access** – Connect with any VNC client
- **SSH Access** – Remote shell into the container
- **Tailscale VPN** – Connect securely from anywhere (optional)
- **Auto-refresh** – Chrome auto-refreshes every 20 seconds
- **Lightweight** – Only Chrome + VNC, no heavy desktop

## Quick Start

```bash
git clone https://github.com/acherlab-ai/replit-ubuntu-vnc.git
cd replit-ubuntu-vnc
bash setup.sh
```

## Usage

### 1. Basic (no Tailscale)

```bash
bash setup.sh
```

### 2. With Tailscale VPN

```bash
export TAILSCALE_AUTH_KEY=tskey-auth-xxxxx
bash setup.sh
```

### 3. Custom ports

```bash
SSH_PORT=2222 VNC_PORT=5901 bash setup.sh
```

## Connect

| Service | Host | Port | Credentials |
|---------|------|------|-------------|
| **SSH** | `localhost` | `2222` | root / root123 |
| **VNC** | `localhost` | `5901` | root123 |
| **SSH (Tailscale)** | `100.x.x.x` | `2222` | root / root123 |
| **VNC (Tailscale)** | `100.x.x.x` | `5901` | root123 |

## Files

| File | Purpose |
|------|---------|
| `Dockerfile.chrome` | Docker image: Ubuntu + Chrome + VNC + SSH |
| `setup.sh` | One-click setup script |
| `.replit` | Replit platform configuration |

## Requirements

- Docker (available in Replit)
- Nix package manager (available in Replit)
- Tailscale auth key (optional, for VPN)

## Notes

- VNC runs in userspace networking mode (no TUN device required)
- Chrome runs with `--no-sandbox` (root in container)
- Auto-refresh sends F5 every 20 seconds via xdotool
