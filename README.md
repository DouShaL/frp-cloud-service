# 云服务器穿透校园网  
  
#### 介绍  
内网穿透  

#### 软件架构  
校园网主机frpc客户端->云服务器frps客户端  


#### 安装教程  
解压即可  
   
  
#### 使用说明  
  
使用open-ports.sh脚本开放所需端口  
  
云服务器常驻  
sudo vim /etc/systemd/system/frps.service  
{  
[Unit]  
Description=Frp Server Service  
After=network.target  
  
[Service]  
Type=simple  
！如果FRP需要绑定特权端口（<1024），使用root用户  
User=root  
！确保工作目录存在且有适当权限  
WorkingDirectory=/root/frp_0.54.0_linux_amd64  
！使用绝对路径指向frps可执行文件  
ExecStart=/root/frp_0.54.0_linux_amd64/frps -c /root/frp_0.54.0_linux_amd64/frps.ini  
Restart=on-failure  
RestartSec=5s  
  
[Install]  
WantedBy=multi-user.target  
}  
sudo systemctl daemon-reload  
sudo systemctl start frps  
sudo systemctl enable frps  
sudo systemctl status frps  
  
  
windows端自启  
  
脚本frpc_watchdog.ps1  
设置脚本自启  
按 Win + R，输入 shell:startup 并回车  
创建一个快捷方式指向你的 PowerShell 脚本  
或者使用计划任务在登录时运行这个脚本  



## DGX Spark（Linux ARM64）部署包

项目现在包含独立目录 `frp_0.54.0_linux_arm64/`，用于和现有 Windows、Linux AMD64 文件一起分发。目录中有 DGX Spark 专用 `frpc.toml`、安装脚本和说明；但当前环境无法连接 GitHub，ARM64 `frpc` 可执行文件尚未放入。请将官方 frp v0.54.0 Linux ARM64 发布包中的 `frpc` 与 `LICENSE` 放入该目录。不要将 AMD64 文件改名冒充 ARM64。

在 `frp_0.54.0_linux_arm64/frpc.toml` 中设置可访问的 frps 公网地址、匹配的认证 token，并按需启用/修改代理。配置文件包含密钥，部署后请执行 `chmod 600 frpc.toml`，不要提交真实 token。

复制项目到 DGX Spark 后运行：

```bash
cd frp_0.54.0_linux_arm64
uname -m                         # 应为 aarch64
chmod +x frpc
./frpc --version                 # 确认 ARM64 二进制可运行
sudo ./install-frpc.sh           # 安装并启用 systemd 开机自启
sudo journalctl -u frpc -f       # 查看运行日志
```

脚本会检查 `aarch64`，并使用当前目录中的 `frpc` 与 `frpc.toml` 创建 systemd 服务。云服务器防火墙/安全组需开放 frps 监听端口及配置中用到的 `remotePort`。详细说明见 `frp_0.54.0_linux_arm64/README.md`。


## 发布前配置说明

配置文件中的 `YOUR_FRPS_PUBLIC_IP_OR_DOMAIN` 和 `REPLACE_WITH_YOUR_FRPS_TOKEN` 都是占位符。上传/分发前请勿填入个人服务器地址或真实 token；使用者应自行替换，并确保客户端 token 与 frps 服务端一致。
