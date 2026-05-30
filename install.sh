#!/bin/bash
# codex-wsl-rc installer
# One-command setup: curl -fsSL <raw-url> | bash
set -e

SCRIPT_NAME="codex-remote-control.sh"
SERVICE_NAME="codex-remote-control.service"
SCRIPT_DIR="${HOME}/.local/scripts"
SYSTEMD_DIR="${HOME}/.config/systemd/user"

echo "==> codex-wsl-rc installer"

# --- preflight checks ---
if ! command -v codex &>/dev/null; then
    echo "ERROR: codex CLI not found. Install it first: https://developers.openai.com/codex/cli"
    exit 1
fi

if ! systemctl --user is-system-running &>/dev/null; then
    echo "ERROR: systemd user instance not available. Ensure WSL2 has systemd=true in /etc/wsl.conf"
    exit 1
fi

# --- install files ---
echo "--> Installing wrapper script to ${SCRIPT_DIR}/${SCRIPT_NAME}"
mkdir -p "${SCRIPT_DIR}"
cp "$(dirname "$0")/${SCRIPT_NAME}" "${SCRIPT_DIR}/${SCRIPT_NAME}"
chmod +x "${SCRIPT_DIR}/${SCRIPT_NAME}"

echo "--> Installing systemd service to ${SYSTEMD_DIR}/${SERVICE_NAME}"
mkdir -p "${SYSTEMD_DIR}"
cp "$(dirname "$0")/${SERVICE_NAME}" "${SYSTEMD_DIR}/${SERVICE_NAME}"

# --- enable & start ---
systemctl --user daemon-reload
systemctl --user enable --now "${SERVICE_NAME}"

echo ""
echo "==> Done. Check status with:"
echo "    systemctl --user status codex-remote-control"
echo "    journalctl --user -u codex-remote-control -f"
