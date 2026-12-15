# frpc for DGX Spark (Linux ARM64)

This directory is intended to be bundled alongside the existing Windows and Linux AMD64 frp files.

1. Put the official frp v0.54.0 Linux ARM64 `frpc` binary and `LICENSE` in this directory. The current workspace could not fetch the binary due to unavailable network, so the binary is intentionally not faked or replaced with the AMD64 one.
2. Edit `frpc.toml`: configure the reachable frps address, its port, and matching authentication. Enable/edit the proxy entries for services you need.
3. On DGX Spark, from this directory run `chmod +x frpc && ./frpc --version` to verify the binary is ARM64.
4. Run `sudo ./install-frpc.sh` to copy the client/config into `/opt/frp-cloud-service/frp_0.54.0_linux_arm64` and enable the systemd service. It checks `aarch64` and refuses to register if the bundled binary is absent.
5. Use `sudo journalctl -u frpc -f` to inspect logs. Open the corresponding `remotePort` in the server's firewall/security group.

Do not commit or distribute a real production token. Keep the config private (`chmod 600 frpc.toml`).
