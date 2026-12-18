# vpnctl

A `torctl`-style command-line controller that manages and rotates Proton VPN / WireGuard SOCKS5 exit nodes on a remote Linux host (`fedora-mini`) from your local workstation (`fedora-laptop`) over SSH.

## Commands
- `vpnctl start` — Start the remote WireGuard SOCKS5 service on `fedora-mini`
- `vpnctl stop` — Stop the remote WireGuard SOCKS5 service on `fedora-mini`
- `vpnctl rotate` — Rotate to a fresh exit node IP on `fedora-mini`
- `vpnctl status` — Display active profile, exit IP, and pool statistics
- `vpnctl ip` — Query and display the active remote exit IP
- `vpnctl run <cmd...>` — Execute any local command tunneled through `fedora-mini`'s SOCKS5 proxy

## Configuration
Copy `.env.example` to `~/.config/vpnctl/.env` to customize `VPNCTL_REMOTE_HOST` or `VPNCTL_BRIDGE_URL`.

## Credits
- [wireproxy](https://github.com) — Userspace WireGuard SOCKS5 proxy.
- [torctl](https://github.com) — CLI UX inspiration for simple start/stop/rotate/status workflows.
