# codex-wsl-rc

Auto-start [Codex CLI](https://developers.openai.com/codex/cli) remote control on WSL2 boot via systemd.

## The problem

When you close a WSL2 terminal, all processes are killed abruptly — no graceful shutdown. The next time you open WSL2 and run `codex remote-control`, you often see:

```
Starting app-server with remote control enabled...
Error: Remote control is enabled on <hostname> but the connection is errored.
```

This happens because:

1. **Stale server-side state** — OpenAI's remote control server still thinks your machine is connected from the previous session. It takes a few seconds to detect the dead connection and clean up.
2. **WSL2 networking delay** — the virtual NIC, DNS relay, and routing table take a moment to initialize after VM start.

After a few seconds, the server-side state is cleaned and a second attempt succeeds.

## The solution

A systemd user service that:

- Cleans up stale socket/lock files left by the previous WSL2 session
- Waits for WSL2 networking to be ready
- Starts `codex remote-control` on boot
- Auto-restarts on transient failures with a 5-second backoff (giving the server time to clean up)

## Install

```bash
git clone https://github.com/luyh7/codex-wsl-rc.git
cd codex-wsl-rc
./install.sh
```

Or one-liner:

```bash
curl -fsSL https://raw.githubusercontent.com/luyh7/codex-wsl-rc/main/install.sh | bash
```

### Prerequisites

- **WSL2** with `systemd=true` in `/etc/wsl.conf`:
  ```ini
  [boot]
  systemd=true
  ```
- **Codex CLI** installed at `~/.local/bin/codex`

## Usage

```bash
# Check if the service is running
systemctl --user status codex-remote-control

# View live logs
journalctl --user -u codex-remote-control -f

# Stop temporarily
systemctl --user stop codex-remote-control

# Start again
systemctl --user start codex-remote-control

# Disable auto-start
systemctl --user disable codex-remote-control
```

## How it works

```
WSL2 boot
  └─> systemd --user starts
        └─> codex-remote-control.service
              └─> codex-remote-control.sh
                    ├─ rm -f stale socket + lock         # cleanup
                    ├─ sleep 2                            # wait for network
                    └─ exec codex remote-control          # start
                          │
                          ├─ fails? → exit ≠0 → RestartSec=5s → retry
                          └─ succeeds → stays running
```

- **Does not interfere** with the Windows Codex app — the app-server started by remote control handles both local connections (from `wsl.exe` codex commands) and remote connections (from mobile/other devices).
- **Idempotent** — the control socket check prevents duplicate instances.

## Files

| File | Purpose |
|------|---------|
| `codex-remote-control.sh` | Wrapper script: cleanup stale files, wait for network, exec codex |
| `codex-remote-control.service` | systemd user service definition |
| `install.sh` | One-command installer |

## License

MIT
