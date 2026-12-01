#!/usr/bin/env bash
# Install the AMD GPU compatibility shim for 1Panel v1.
# Run with: sudo bash install.sh
set -euo pipefail

SHIM_DIR=/opt/amd-gpu-shim/bin
DROPIN_DIR=/etc/systemd/system/1panel.service.d
DROPIN="$DROPIN_DIR/10-amd-gpu-shim.conf"
SRC="$(cd "$(dirname "$0")" && pwd)/nvidia-smi"

if [ "$(id -u)" -ne 0 ]; then
    echo "ERROR: must run as root (sudo bash $0)" >&2
    exit 1
fi
if ! command -v systemctl >/dev/null 2>&1; then
    echo "ERROR: systemctl not found" >&2
    exit 1
fi

echo "==> Installing shim into $SHIM_DIR"
install -d -m 0755 "$SHIM_DIR"
install -m 0755 "$SRC" "$SHIM_DIR/nvidia-smi"

echo "==> Scoping shim to 1panel.service via systemd drop-in"
install -d -m 0755 "$DROPIN_DIR"
cat > "$DROPIN" <<'EOF'
[Service]
Environment="PATH=/opt/amd-gpu-shim/bin:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin"
EOF

echo "==> Reloading systemd and restarting 1Panel"
systemctl daemon-reload
systemctl restart 1panel

echo "==> Installed. Verify with:"
echo "    sudo systemctl show 1panel -p Environment"
echo "    sudo 1panel status"
echo "Then refresh the 1Panel GPU monitoring page."
