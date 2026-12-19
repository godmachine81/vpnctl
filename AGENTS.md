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
