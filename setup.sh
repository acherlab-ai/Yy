#!/bin/bash
set -e

echo "=== Replit Auto Setup: Tailscale + Ubuntu Chrome VNC ==="

# --- Config ---
TAILSCALE_AUTH_KEY="${TAILSCALE_AUTH_KEY:-}"
SSH_PORT="${SSH_PORT:-2222}"
VNC_PORT="${VNC_PORT:-5901}"
VNC_GEOMETRY="${VNC_GEOMETRY:-1280x720}"
ROOT_PASS="${ROOT_PASS:-root123}"
VNC_PASS="${VNC_PASS:-root123}"

# --- 1. Install Nix packages ---
echo "[1/5] Installing Tailscale via Nix..."
nix profile install nixpkgs#tailscale 2>/dev/null || true
export PATH="$HOME/.nix-profile/bin:$PATH"

# --- 2. Start Tailscale (userspace) ---
echo "[2/5] Starting Tailscale..."
if [ -n "$TAILSCALE_AUTH_KEY" ]; then
  sudo killall tailscaled 2>/dev/null || true
  sudo tailscaled --state=/tmp/tailscaled.state --socket=/tmp/tailscaled.sock \
    --tun=userspace-networking > /dev/null 2>&1 &
  sleep 2
  tailscale --socket /tmp/tailscaled.sock up --authkey="$TAILSCALE_AUTH_KEY" 2>&1
  echo "  Tailscale IP: $(tailscale --socket /tmp/tailscaled.sock ip -4 2>/dev/null)"
else
  echo "  SKIP: TAILSCALE_AUTH_KEY not set. Set it to enable Tailscale."
fi

# --- 3. Build Docker Chrome image ---
echo "[3/5] Building Ubuntu Chrome VNC Docker image..."
if [ ! -f Dockerfile.chrome ]; then
  echo "  ERROR: Dockerfile.chrome not found!"
  exit 1
fi
docker build -t ubuntu-chrome -f Dockerfile.chrome . 2>&1 | tail -3

# --- 4. Run container ---
echo "[4/5] Starting container..."
docker stop ubuntu-chrome 2>/dev/null || true
docker rm ubuntu-chrome 2>/dev/null || true

docker run -d --name ubuntu-chrome \
  -p "$SSH_PORT:22" -p "$VNC_PORT:5901" \
  --restart unless-stopped ubuntu-chrome 2>&1

# --- 5. Show info ---
sleep 3
TS_IP=""
if [ -n "$TAILSCALE_AUTH_KEY" ]; then
  TS_IP=$(tailscale --socket /tmp/tailscaled.sock ip -4 2>/dev/null || true)
fi

echo ""
echo "=== DONE ==="
echo "  SSH:   ssh -p $SSH_PORT root@localhost  (pass: $ROOT_PASS)"
echo "  VNC:   localhost:$VNC_PORT  (pass: $VNC_PASS)"
if [ -n "$TS_IP" ]; then
  echo "  TS:    ssh -p $SSH_PORT root@$TS_IP"
  echo "  TS:    $TS_IP:$VNC_PORT"
fi
echo "  Chrome auto-refresh: F5 every 20s"
echo ""
echo "To set Tailscale auth key next time:"
echo "  export TAILSCALE_AUTH_KEY=tskey-xxx"
echo "  bash setup.sh"
