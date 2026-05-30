#!/bin/bash
# codex-wsl-rc — Auto-start codex remote-control on WSL2 boot via systemd
# https://github.com/luyh7/codex-wsl-rc
#
# This wrapper handles two WSL2-specific race conditions:
#   1. Stale control socket / lock files left by the abruptly killed
#      previous session (WSL2 shutdown kills all processes without cleanup).
#   2. WSL2 virtual networking not yet ready — the NIC, DNS relay,
#      and route table take a moment after VM start.
#
# After cleanup and a short delay, it exec's into codex so systemd can
# track the PID directly and deliver SIGTERM for graceful shutdown.

CODEX_BIN="${HOME}/.local/bin/codex"
CONTROL_SOCK="${HOME}/.codex/app-server-control/app-server-control.sock"
STARTUP_LOCK="${HOME}/.codex/app-server-control/app-server-startup.lock"

# 1. Clean up leftover files from the previous (abruptly killed) session.
rm -f "${CONTROL_SOCK}" "${STARTUP_LOCK}"

# 2. Wait for WSL2 virtual networking to be ready.
sleep 2

# 3. Replace this script with the actual codex process.
exec "${CODEX_BIN}" remote-control
