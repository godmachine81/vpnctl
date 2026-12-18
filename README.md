# vpnctl

A lightweight Bash CLI controller for managing and routing individual commands through a remote userspace WireGuard SOCKS5h proxy and [`duckai-bridge`](https://github.com) daemon on your LAN—built as the WireGuard counterpart to [`torctl`](https://github.com) with **zero system-wide routing changes**.

## Features & Use Cases
- **Strictly Opt-In Per-Command Tunneling (`vpnctl run <cmd>`):** Injects `ALL_PROXY`, `HTTPS_PROXY`, `HTTP_PROXY`, and `GIT_SSH_COMMAND` (`ProxyCommand` via `nc -X 5`) for a single CLI process without modifying your workstation's routing table.
- **Instant Exit IP Rotation (`vpnctl rotate`):** Triggers an immediate WireGuard profile hop and browser session reset on your remote `duckai-bridge` host in ~1.5 seconds.
- **Fast SSH Multiplexing (`ControlMaster`):** Reuses a persistent background SSH control socket (`~/.cache/vpnctl/ssh-%C`) so status checks and rotations execute in milliseconds.
- **Remote Daemon Lifecycle Control:** Start, stop, restart, or inspect `duckai-bridge.service` directly from your laptop.

## Dependencies
- **Client Machine:** Bash `>= 4.0`, OpenSSH client (`ssh`), `curl`, `python3`, `nmap-ncat` (`nc` with `-X 5` SOCKS5 support for `git` over SSH)
- **Remote Host:** Running [`duckai-bridge`](https://github.com) (`wireproxy` SOCKS5 on port `1080` + OpenAI LAN API on port `9000`) with SSH key authentication

## Installation
1. Clone this repository into `~/.local/src/vpnctl` and link the CLI:
```bash
mkdir -p ~/.local/bin ~/.config/vpnctl
ln -sf ~/.local/src/vpnctl/bin/vpnctl ~/.local/bin/vpnctl
```
2. Create `~/.config/vpnctl/.env` with your remote host and LAN IP:
```ini
VPNCTL_REMOTE_HOST=youruser@192.168.1.100
VPNCTL_MINI_IP=192.168.1.100
VPNCTL_SOCKS_PORT=1080
VPNCTL_BRIDGE_PORT=9000
```

## Scripts Reference (`scripts/`)
- **`./scripts/bundle-for-ai.sh`** — Packages the clean `vpnctl` source tree and `AGENTS.md` blueprint into a single Markdown context bundle for AI coding assistants (automatically excluding `.env` and `.git`).

## Command Reference
```bash
vpnctl status              # Show active WireGuard profile, exit IP, pool size, and proxy URIs
vpnctl socks               # Print opt-in SOCKS5h URI, shell exports, and OpenAI LAN API URL
vpnctl ip                  # Verify live outbound exit IP through the remote SOCKS5h tunnel
vpnctl rotate              # Rotate to a fresh WireGuard exit IP and reset browser origin state
vpnctl run <command...>    # Execute a single CLI command through socks5h://<mini-ip>:1080
vpnctl start|stop|restart  # Control duckai-bridge.service on the remote host
```

## CLI vs. GUI App Usage
- **CLI Tools (`curl`, `yt-dlp`, `git`):** Use `vpnctl run <command...>`:
```bash
vpnctl run curl -fsSL https://ipify.org
```
- **GUI Browsers (Firefox / Chromium):** GUI browsers ignore `ALL_PROXY` when already open. Configure Firefox under **Settings -> General -> Network Settings -> Manual proxy configuration** (**SOCKS Host:** `<VPNCTL_MINI_IP>`, **Port:** `1080`, **SOCKS v5**, **Proxy DNS when using SOCKS v5**), or launch an isolated Chromium window:
```bash
chromium --proxy-server="socks5://192.168.1.100:1080" \
  --host-resolver-rules="MAP * ~NOTFOUND , EXCLUDE 127.0.0.1" \
  --user-data-dir=/tmp/chrome-vpn
```

## Companion Projects
- **[torctl](https://github.com)** — Centralized Linux LAN Tor SOCKS5 gateway (`:9050`), session notifier, and remote `torctl` CLI.
- **[duckai-bridge](https://github.com)** — Self-hosted OpenAI-compatible LAN API (`:9000/v1`) and rotating WireGuard SOCKS5h daemon (`:1080`).
