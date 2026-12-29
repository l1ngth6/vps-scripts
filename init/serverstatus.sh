#!/usr/bin/env bash

client_url="https://raw.githubusercontent.com/l1ngth6/serverstatus-installer/main/ssr-client.sh"
client_unit="/etc/systemd/system/ssr-client.service"
legacy_unit="/etc/systemd/system/stat_client.service"

if [[ -f /etc/alpine-release ]]; then
  echo "Alpine 暂不支持此探针客户端，ssr-client.sh 需要 systemd。"
  exit 1
fi
if ! command -v curl >/dev/null 2>&1; then
  echo "缺少 curl，请先安装 curl 和 ca-certificates。"
  exit 1
fi

# 无参数时，ssr-client.sh 会自动选择首次安装或管理菜单。
args=()
installed=false
if [[ -f "$client_unit" ]]; then
  installed=true
elif [[ -f "$legacy_unit" ]]; then
  read -r -p "检测到旧版 stat_client.service，是否迁移到 ssr-client.service？[y/N]: " migrate || exit 0
  [[ "$migrate" =~ ^[Yy]$ ]] || exit 0
  args=(migrate)
fi

client_script="$(mktemp /tmp/ssr-client.XXXXXXXX)" || exit 1
trap 'rm -f "$client_script"' EXIT
if ! curl -q --proto '=https' --proto-redir '=https' --connect-timeout 15 --max-time 60 \
    --retry 1 -fsSL -o "$client_script" "$client_url" \
    || [[ ! -s "$client_script" ]] || ! bash -n "$client_script"; then
  echo "下载 ssr-client.sh 失败或脚本无效，请检查网络及 ca-certificates。"
  exit 1
fi

bash "$client_script" "${args[@]}" || exit $?

# 安装、迁移或卸载后保留结果，直接退出管理菜单时不暂停。
if [[ -t 0 && ( "$installed" == false || ! -f "$client_unit" ) ]]; then
  read -r -p "按回车继续..." _ || exit 0
fi
