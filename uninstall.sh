#!/usr/bin/env bash
# Remove the AMD GPU compatibility shim and restore 1Panel's original PATH.
# Run with: sudo bash uninstall.sh
set -euo pipefail

SHIM_DIR=/opt/amd-gpu-shim/bin
DROPIN_DIR=/etc/systemd/system/1panel.service.d
DROPIN="$DROPIN_DIR/10-amd-gpu-shim.conf"

if [ "$(id -u)" -ne 0 ]; then
    echo "ERROR: must run as root (sudo bash $0)" >&2
    exit 1
fi

echo "==> Removing shim and systemd drop-in"
rm -f "$SHIM_DIR/nvidia-smi"
rmdir "$SHIM_DIR" 2>/dev/null || true
rmdir "/opt/amd-gpu-shim" 2>/dev/null || true
rm -f "$DROPIN"
rmdir "$DROPIN_DIR" 2>/dev/null || true

echo "==> Reloading systemd and restarting 1Panel"
systemctl daemon-reload
systemctl restart 1panel

echo "==> Uninstalled."
