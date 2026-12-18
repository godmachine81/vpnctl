# vpnctl

A lightweight, `torctl`-style Bash CLI controller for managing and routing individual commands through a remote userspace WireGuard SOCKS5 proxy and `duckai-bridge` instance on your LAN—with **zero system-wide routing changes**.

## Features & Use Cases
- **Strictly Opt-In Per-Command Tunneling (`vpnctl run <cmd>`):** Injects `ALL_PROXY`, `HTTPS_PROXY`, `HTTP_PROXY`, and `GIT_SSH_COMMAND` (`ProxyCommand` via `nc -X 5`) for a single process without touching your desktop's network routes.
- **Instant Exit IP Rotation (`vpnctl rotate`):** Triggers an immediate WireGuard profile hop and browser session reset on your remote bridge host in ~1.5 seconds.
- **Fast SSH Multiplexing (`ControlMaster`):** Reuses a persistent background SSH control socket (`~/.cache/vpnctl/ssh-%C`) so status checks and rotations execute in milliseconds.
- **Service Lifecycle Management:** Start, stop, restart, or inspect the remote `duckai-bridge.service` directly from your workstation.

## Dependencies
- **Client Machine:** Bash `>= 4.0`, OpenSSH client (`ssh`), `curl`, `python3`, `nmap-ncat` (`nc` with `-X 5` SOCKS5 support for `git` over SSH)
- **Remote Host:** Running `duckai-bridge` (`wireproxy` SOCKS5 on port `1080` + OpenAI LAN API on port `9000`) with SSH key authentication

## Installation
1. Clone the repository into `~/.local/src/vpnctl` and run `./scripts/install.sh`.
2. Edit `~/.config/vpnctl/.env` with your remote host and LAN IP:
```ini
VPNCTL_REMOTE_HOST=youruser@192.168.1.100
VPNCTL_MINI_IP=192.168.1.100
VPNCTL_SOCKS_PORT=1080
VPNCTL_BRIDGE_PORT=9000
```

## Command Reference
```bash
vpnctl status              # Show active WireGuard profile, exit IP, pool size, and proxy URIs
vpnctl socks               # Print opt-in SOCKS5h URI, shell exports, and OpenAI LAN API URL
vpnctl ip                  # Verify live outbound exit IP through the remote SOCKS5h tunnel
vpnctl rotate              # Rotate to a fresh WireGuard exit IP and reset browser origin state
vpnctl run <command...>    # Execute a single command through socks5h://<mini-ip>:1080
vpnctl start|stop|restart  # Control duckai-bridge.service on the remote host
```

## Usage Examples
```bash
# Check your current exit IP through the tunnel
vpnctl run curl -fsSL https://ipify.org

# Run yt-dlp or curl through the tunnel while keeping your browser on your home IP
vpnctl run yt-dlp "https://example.com"

# Configure a browser (e.g., Firefox) manually for opt-in SOCKS5h:
#   SOCKS Host: <VPNCTL_MINI_IP>   Port: 1080   SOCKS v5   [x] Proxy DNS when using SOCKS v5
```
