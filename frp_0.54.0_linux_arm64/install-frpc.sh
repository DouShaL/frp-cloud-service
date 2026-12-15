#!/usr/bin/env bash
set -euo pipefail

# Install frpc from this bundled directory and register it with systemd.
# Run from the project root or this directory; optional argument is config path.
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
FRPC="${SCRIPT_DIR}/frpc"
CONFIG="${1:-${SCRIPT_DIR}/frpc.toml}"
SERVICE_FILE="/etc/systemd/system/frpc.service"

if [[ "$(uname -m)" != "aarch64" ]]; then
  echo "错误：当前架构为 $(uname -m)，需要 DGX Spark 的 aarch64。" >&2
  exit 1
fi
if [[ ! -x "$FRPC" ]]; then
  echo "未找到可执行文件：$FRPC" >&2
  echo "请将官方 frp v0.54.0 Linux ARM64 发布包解压到此目录，勿使用 linux_amd64/frpc。" >&2
  exit 1
fi
if [[ ! -f "$CONFIG" ]]; then
  echo "配置文件不存在：$CONFIG" >&2
  exit 1
fi

# Copy the binary/config into a stable location so systemd does not depend on the
# original bundle path remaining mounted or writable.
INSTALL_DIR="/opt/frp-cloud-service/frp_0.54.0_linux_arm64"
sudo install -d -m 755 "$INSTALL_DIR"
sudo install -m 755 "$FRPC" "$INSTALL_DIR/frpc"
sudo install -m 600 "$CONFIG" "$INSTALL_DIR/frpc.toml"
FRPC="$INSTALL_DIR/frpc"
CONFIG="$INSTALL_DIR/frpc.toml"

sudo tee "$SERVICE_FILE" >/dev/null <<UNIT
[Unit]
Description=frp client (DGX Spark)
Wants=network-online.target
After=network-online.target

[Service]
Type=simple
ExecStart=$FRPC -c $CONFIG
Restart=on-failure
RestartSec=5s

[Install]
WantedBy=multi-user.target
UNIT
sudo systemctl daemon-reload
sudo systemctl enable --now frpc
sudo systemctl --no-pager --full status frpc
