# AGENTS.md — vpnctl Maintainer & AI Agent Blueprint

## 1. Purpose
`vpnctl` is a lightweight, `torctl`-inspired CLI controller installed on a client
workstation (`fedora-laptop`) that manages, rotates, and tunnels traffic through
a remote userspace WireGuard proxy host (your remote VPN host) over SSH without
modifying local network routes or requiring root privileges.

## 2. Architecture & Invariants
- **Remote Execution Only:** WireGuard `.conf` profiles remain strictly on the
  remote host (`~/.config/duckai-bridge/profiles/`). `vpnctl` never
  downloads or stores private keys locally.
- **Zero-Leak Tunneling (`vpnctl run`):** Uses an on-demand SSH local port
  forward (`-L 127.0.0.1:<port>:127.0.0.1:1080 (SOCKS5h) and :8118 (HTTP CONNECT)`) paired with `ALL_PROXY=socks5h://`
  so DNS resolution always happens inside the remote WireGuard tunnel.
- **Configuration:** Reads optional overrides from `~/.config/vpnctl/.env`.

## Diagnostics, Logs & Optional Auth
- **`vpnctl status` / `vpnctl doctor`:** Performs live gateway LAN ping, end-to-end `:1080` SOCKS5h latency, `:8118` HTTP proxy check, remote SOCKS5h DNS resolution verification, and direct WAN IP leak detection.
- **`vpnctl logs [lines]`:** Streams recent `journald` entries for `duckai-bridge.service` and `duckai-sweep.service` from the remote gateway.
- **`vpnctl auth-enable` / `auth-disable`:** Generates and deploys 256-bit API keys and 128-bit `wireproxy` credentials across both remote gateway and local `~/.config/vpnctl/.env` (`chmod 600`).
