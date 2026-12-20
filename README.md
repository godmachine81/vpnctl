# vpnctl

`vpnctl` is a lightweight Bash CLI controller that lets you manage a remote `duckai-bridge` gateway over SSH and route individual terminal commands through its WireGuard SOCKS5h proxy (`:1080`) without changing your workstation's system-wide network routes.

## What It Does
- **Per-Command VPN Tunneling (`vpnctl run <cmd...>`):** Sets `ALL_PROXY`, `HTTPS_PROXY`, `HTTP_PROXY`, and `GIT_SSH_COMMAND` (`nc -X 5`) for a single command so only that process uses the VPN tunnel.
- **Live Sanity, Latency & Leak Check (`vpnctl status` / `vpnctl doctor`):** Measures gateway LAN ping (`ms`), end-to-end `:1080` SOCKS5h latency (`ms`), `:8118` HTTP proxy reachability, remote DNS resolution inside the tunnel, and direct WAN IP leak protection.
- **Instant Exit IP Rotation (`vpnctl rotate`):** Hops your remote gateway to the next WireGuard profile and resets browser session state in roughly one second.
- **One-Command Credential Management (`vpnctl auth-enable` / `auth-disable`):** Generates a 256-bit API key (`:9000`) and 128-bit proxy password (`:1080` / `:8118`), applies them to your remote gateway over SSH, and saves them locally with `chmod 600`.
- **Fast SSH Multiplexing (`ControlMaster`):** Reuses a persistent background SSH socket (`~/.cache/vpnctl/ssh-%C`) so status checks, log inspection, and service commands execute immediately.

## Dependencies
- **Client Workstation:** Bash `>= 4.0`, OpenSSH client (`ssh`), `curl`, `python3`, `iputils` (`ping`), and `nmap-ncat` (`nc` with `-X 5` SOCKS5 support for `git` over SSH)
- **Remote Gateway:** A running `duckai-bridge` instance accessible via SSH keys

## Installation
1. Clone this repository into `~/.local/src/vpnctl` and link the executable:
```bash
mkdir -p ~/.local/bin ~/.config/vpnctl
ln -sf ~/.local/src/vpnctl/bin/vpnctl ~/.local/bin/vpnctl
```
2. Create `~/.config/vpnctl/.env` (`chmod 600`) from `.env.example`:
```ini
VPNCTL_REMOTE_HOST=youruser@192.168.1.100
VPNCTL_MINI_IP=192.168.1.100
VPNCTL_HOST_LABEL=vpn-gateway
VPNCTL_SOCKS_PORT=1080
VPNCTL_HTTP_PORT=8118
VPNCTL_BRIDGE_PORT=9000
```

## Command, Argument & Flag Reference

| Syntax | Arguments / Flags | Description |
| :--- | :--- | :--- |
| `vpnctl status` | *(none)* | Displays active WireGuard profile, pool size, gateway LAN ping, live `:1080` SOCKS5h & `:8118` HTTP exit IPs, remote DNS status, leak check (`PASS`/`LEAK`), and proxy URIs. |
| `vpnctl doctor` | *(none)* | Runs the standalone latency, remote DNS, and direct WAN IP leak check against the gateway. |
| `vpnctl socks` | *(none)* | Prints the `:1080` SOCKS5h URI, `:8118` iOS Wi-Fi HTTP proxy details, shell export commands, and `:9000/v1` OpenAI API URL. |
| `vpnctl ip` | *(none)* | Prints only the live outbound exit IP address seen through `socks5h://<host>:1080`. |
| `vpnctl rotate` | *(none)* | Hops the remote gateway to the next healthy WireGuard `.conf` profile and resets browser origin state. |
| `vpnctl run <command...>` | `<command...>` (required) | Executes any CLI command and its arguments through `socks5h://<host>:1080` without altering system routes. |
| `vpnctl logs [lines]` | `[lines]` (optional, default `40`) | Streams the most recent `journald` log lines from `duckai-bridge.service` and `duckai-sweep.service` on the gateway. |
| `vpnctl auth-enable` | *(none)* | Generates a 256-bit API key and 128-bit proxy password, configures both gateway and client `.env` files (`chmod 600`), and restarts the daemon. |
| `vpnctl auth-disable` | *(none)* | Removes API and proxy credentials from both gateway and client `.env` files and restarts in open LAN mode. |
| `vpnctl start\|stop\|restart` | `start`, `stop`, or `restart` | Starts, stops, or restarts `duckai-bridge.service` on the remote gateway. |
| `vpnctl help` | `-h`, `--help`, or `help` | Prints the built-in CLI usage summary. |

## Configuration Reference (`~/.config/vpnctl/.env`)

| Variable | Default | Description |
| :--- | :--- | :--- |
| `VPNCTL_REMOTE_HOST` | *(required)* | SSH destination (`user@host-ip` or SSH config alias) for the remote gateway. |
| `VPNCTL_MINI_IP` | *(derived from host)* | LAN IP address of the remote gateway used for proxy connections and LAN ping. |
| `VPNCTL_HOST_LABEL` | *(same as IP)* | Optional friendly display label shown in status output. |
| `VPNCTL_SOCKS_PORT` | `1080` | Remote SOCKS5h proxy port. |
| `VPNCTL_HTTP_PORT` | `8118` | Remote HTTP CONNECT proxy port for iOS Wi-Fi clients. |
| `VPNCTL_BRIDGE_PORT` | `9000` | Remote OpenAI-compatible API port. |
| `VPNCTL_API_KEY` | *(empty)* | Bearer token sent to `/admin/*` endpoints (managed automatically by `vpnctl auth-enable`). |
| `VPNCTL_PROXY_USER` | *(empty)* | Proxy username embedded into `SOCKS_URI` and `HTTP_URI` when auth is enabled. |
| `VPNCTL_PROXY_PASS` | *(empty)* | Proxy password embedded into `SOCKS_URI` and `HTTP_URI` when auth is enabled. |

## Usage Examples
- **Tunnel a single command (`curl`, `yt-dlp`, `git`):**
```bash
vpnctl run curl -fsSL https://ifconfig.me
vpnctl run git clone git@github.com:user/repo.git
```
- **Inspect the last 100 log lines from your gateway:**
```bash
vpnctl logs 100
```
- **Desktop GUI Browsers (Firefox / Chromium):** Running browsers ignore `ALL_PROXY`. In Firefox, open **Settings -> General -> Network Settings -> Settings...**, pick **Manual proxy configuration**, leave HTTP/HTTPS blank, set **SOCKS Host** to `<VPNCTL_MINI_IP>` and **Port** to `1080`, select **SOCKS v5**, check **Proxy DNS when using SOCKS v5**, and turn **DNS over HTTPS** off.
- **iPhone / iPad Over Wi-Fi (`:8118`):** Because iOS Wi-Fi settings only support HTTP proxies (not raw SOCKS5), open **Settings -> Wi-Fi -> (i) -> Configure Proxy -> Manual**, set **Server** to `<VPNCTL_MINI_IP>` and **Port** to `8118`, and tap **Save**.

## Scripts Reference (`scripts/`)
- `./scripts/bundle-for-ai.sh` — Packages the clean `vpnctl` source tree and `AGENTS.md` blueprint into a single Markdown bundle for AI coding assistants while excluding `.env` and `.git`.

## Companion Projects
- **[duckai-bridge](https://github.com/godmachine81/duckai-bridge)** — Self-hosted OpenAI-compatible LAN API (`:9000/v1`) and rotating WireGuard SOCKS5h/HTTP proxy daemon (`:1080` / `:8118`).
- **[torctl](https://github.com/godmachine81/torctl)** — Centralized Linux LAN Tor SOCKS5 gateway (`:9050`), desktop notifier, and remote `torctl` CLI.
