# vpnctl

Control a remote gateway over SSH and tunnel single terminal commands without changing system routes.

## Commands & Arguments
- `vpnctl status` - Check active profile, live exit IP, latency, and DNS leak status.
- `vpnctl rotate` - Hop to the next WireGuard exit node and reset browser state.
- `vpnctl run <command...>` - Tunnel one command through the SOCKS5h proxy.
- `vpnctl logs [lines]` - View recent service logs from the gateway (default: 40).
- `vpnctl auth-enable` / `auth-disable` - Toggle API key and proxy credentials.
- `vpnctl start|stop|restart` - Manage the remote gateway service.

## Configuration (~/.config/vpnctl/.env)
- `VPNCTL_REMOTE_HOST` - SSH target (`user@host-ip`).
- `VPNCTL_MINI_IP` - Gateway LAN IP address.
- `VPNCTL_SOCKS_PORT` - SOCKS5h port (default `1080`).
- `VPNCTL_HTTP_PORT` - HTTP proxy port for iOS Wi-Fi (default `8118`).
- `VPNCTL_BRIDGE_PORT` - OpenAI API port (default `9000`).
