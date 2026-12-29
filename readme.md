# VPS 自用常用脚本

支持 Debian 12/13 和使用 OpenRC 的 Alpine Linux，继续使用 Bash 运行：

```sh
bash init/main.sh
```

主菜单输入 `3`（SSH）或 `4`（swap）直接运行本地脚本。若本地脚本缺失，
或主动输入 `3r` / `4r`，确认后会下载并运行对应的远程最新版，不覆盖本地文件。
子菜单输入 `0` 直接返回主菜单。主菜单和 swap 菜单中按空回车或输入无效选项可直接重试。

Alpine 请先以 root 安装依赖，再运行脚本：

```sh
apk add bash wget ca-certificates openssh openssh-keygen
bash init/main.sh
```

脚本不会自动安装依赖。SSH 功能要求已经安装并运行 OpenSSH；Alpine
使用 `rc-service sshd reload`，Debian 使用 systemd 重新加载配置。
不适配 Dropbear 或 Alpine diskless 模式。Debian 如缺少命令，可安装
`bash wget curl ca-certificates openssh-server util-linux procps`。

- BBR+FQ：保存到 `/etc/sysctl.d/99-vps-scripts-bbr.conf`，立即加载并检查结果。
  是否可用取决于当前内核；新连接使用新设置，已有连接不会强制切换。
- swap：容量单位为 MiB，只管理 `/swapfile`，保留其他交换设备和配置。
  优先使用 `fallocate`，没有该命令时使用 `dd`；Alpine 会启用 OpenRC 的
  swap 启动服务。面向常见的 ext4/XFS VPS，Btrfs 等需要额外设置的文件系统
  请自行配置 swap。
- SSH：为当前 sudo 用户（直接以 root 运行时为 root）添加公钥，可选择禁用
  密码登录。脚本验证公钥与实际配置后重新加载服务，应用失败恢复配置备份。
  请保留当前会话，并新开终端确认密钥登录正常。
- 探针客户端：主菜单选 `2`，通过 HTTPS 临时下载并运行
  [ssr-client.sh](https://github.com/l1ngth6/serverstatus-installer/blob/main/ssr-client.sh)。
  首次运行按提示输入连接信息（输入可见），已安装时直接打开客户端管理菜单。
  检测到旧版 `stat_client.service` 时可确认迁移，默认取消。此入口仅管理客户端。
  需要 systemd、curl 和 CA 证书，支持 x86_64 和 ARM64，Alpine OpenRC 暂不支持。

BBR 和 swap 需要 root 权限。菜单遇到输入结束（EOF）会退出。
