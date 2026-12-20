# vpnctl

`vpnctl` is a lightweight Bash client that lets you control a remote `duckai-bridge` host over SSH and route individual terminal commands through its WireGuard SOCKS5h proxy (`:1080`) without changing your workstation's system-wide network routes. It serves as the WireGuard counterpart to `torctl`.

## What It Does
- **Per-Command VPN Routing (`vpnctl run <cmd>`):** Sets `ALL_PROXY`, `HTTPS_PROXY`, `HTTP_PROXY`, and `GIT_SSH_COMMAND` (`ProxyCommand` via `nc -X 5`) for a single command so only that process uses the VPN tunnel.
- **Instant Exit IP Rotation (`vpnctl rotate`):** Calls your remote `duckai-bridge` host to hop to the next WireGuard profile and reset browser session state in roughly one second.
- **Fast SSH Multiplexing (`ControlMaster`):** Reuses a persistent background SSH socket (`~/.cache/vpnctl/ssh-%C`) so status checks and service commands run immediately.
- **Remote Daemon Control (`start` / `stop` / `restart`):** Starts, stops, restarts, or inspects `duckai-bridge.service` on your remote host from any client machine on your LAN.

## Dependencies
- **Client Machine:** Bash `>= 4.0`, OpenSSH client (`ssh`), `curl`, `python3`, and `nmap-ncat` (`nc` with `-X 5` SOCKS5 support for `git` over SSH)
- **Remote Host:** A running `duckai-bridge` instance (`wireproxy` SOCKS5 on port `1080` + OpenAI LAN API on port `9000`) accessible via SSH keys

## Installation
1. Clone this repository into `~/.local/src/vpnctl` and link the executable:
```bash
mkdir -p ~/.local/bin ~/.config/vpnctl
ln -sf ~/.local/src/vpnctl/bin/vpnctl ~/.local/bin/vpnctl
```
2. Create `~/.config/vpnctl/.env` with your remote host details:
```ini
VPNCTL_REMOTE_HOST=youruser@192.168.1.100
VPNCTL_MINI_IP=192.168.1.100
VPNCTL_HOST_LABEL=vpn-gateway
VPNCTL_SOCKS_PORT=1080
VPNCTL_HTTP_PORT=8118
VPNCTL_BRIDGE_PORT=9000
```

## Scripts Reference (`scripts/`)
- **`./scripts/bundle-for-ai.sh`** — Packages the clean `vpnctl` source tree and `AGENTS.md` blueprint into a single Markdown bundle for AI coding assistants while automatically excluding `.env` and `.git`.

## Command Reference
```bash
vpnctl status              # Show active profile, live SOCKS5h/HTTP leak check, and proxy URIs
vpnctl socks               # Print opt-in SOCKS5h URI, shell exports, and OpenAI LAN API URL
vpnctl ip                  # Print the live outbound exit IP through the remote SOCKS5h tunnel
vpnctl doctor              # Verify SOCKS5h (:1080), HTTP (:8118), and zero IP/DNS leaks
vpnctl logs [lines]        # Show recent journald logs from the remote gateway (default: 40)
vpnctl rotate              # Hop to the next WireGuard exit IP and reset browser origin state
vpnctl run <command...>    # Run a single CLI command through socks5h://<host-ip>:1080
vpnctl start|stop|restart  # Start, stop, or restart duckai-bridge.service on the remote host
vpnctl auth-enable         # Generate strong API + proxy credentials and configure host & client
vpnctl auth-disable        # Revert to unauthenticated LAN mode on host & client
```

## CLI vs. GUI App Usage
- **CLI Tools (`curl`, `yt-dlp`, `git`):** Prefix any command with `vpnctl run`:
```bash
vpnctl run curl -fsSL https://ipify.org
```
- **GUI Browsers (Firefox / Chromium):** Running desktop browsers ignore `ALL_PROXY`. Configure Firefox under **Settings -> General -> Network Settings -> Settings...**, pick **Manual proxy configuration**, leave HTTP/HTTPS empty, set **SOCKS Host** to `<VPNCTL_MINI_IP>` and **Port** to `1080`, select **SOCKS v5**, and check **Proxy DNS when using SOCKS v5**, or launch an isolated Chromium window:
```bash
chromium --proxy-server="socks5://192.168.1.100:1080" \
  --host-resolver-rules="MAP * ~NOTFOUND , EXCLUDE 127.0.0.1" \
  --user-data-dir=/tmp/chrome-vpn
```

- **iPhone / iPad Over Wi-Fi (`:8118`):** Because iOS Wi-Fi settings only support HTTP proxies (not raw SOCKS5), open **Settings -> Wi-Fi -> (i) -> HTTP Proxy -> Manual**, set **Server** to `<VPNCTL_MINI_IP>` and **Port** to `8118`, and tap **Save**.

## Credits & License
- Built as a companion CLI for [duckai-bridge](https://github.com/godmachine81/duckai-bridge) and [torctl](https://github.com/godmachine81/torctl).
- Maintained by **Ricky Lance Poore** (`TekPro@duck.com`). See `LICENSE` for terms.

## Companion Projects
- **[duckai-bridge](https://github.com/godmachine81/duckai-bridge)** — Self-hosted OpenAI-compatible LAN API (`:9000/v1`) and rotating WireGuard SOCKS5h daemon (`:1080`).
- **[torctl](https://github.com/godmachine81/torctl)** — Client-and-server LAN Tor SOCKS5 proxy (`:9050`), desktop notifier, and remote `torctl` CLI.
