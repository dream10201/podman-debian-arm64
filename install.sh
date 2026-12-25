#!/bin/bash
set -euo pipefail

die() {
    echo "$*" >&2
    exit 1
}

(( EUID == 0 )) || die '请使用 root 运行。'
source /etc/os-release
[[ ${VERSION_CODENAME:-} == trixie && $(dpkg --print-architecture) == arm64 ]] ||
    die '仅支持 Debian 13 (Trixie) arm64。'

releases=https://github.com/dream10201/podman-debian-arm64/releases
download() {
    curl -fsSL --proto '=https' --retry 3 --connect-timeout 15 "$1"
}

manifest=$(download "$releases/latest/download/SHA256SUMS")
read -r digest file <<< "$manifest"
file=${file#./}
[[ $digest =~ ^[0-9a-f]{64}$ && $file =~ ^podman_([0-9]+\.[0-9]+\.[0-9]+)-([0-9]+)[.~]deb13u([0-9]+)_arm64\.deb$ ]] ||
    die '发布文件格式不正确。'
tag=v${BASH_REMATCH[1]}
version=${BASH_REMATCH[1]}-${BASH_REMATCH[2]}~deb13u${BASH_REMATCH[3]}

if current=$(dpkg-query -W -f='${db:Status-Status} ${Version}' podman 2>/dev/null) &&
    [[ $current == installed\ * ]]; then
    current=${current#installed }
    if dpkg --compare-versions "$current" ge "$version"; then
        echo "Podman $current 已安装，无需升级。"
        exit 0
    fi
    echo "升级 Podman $current → $version"
else
    echo "安装 Podman $version"
fi

deb=$(mktemp /tmp/podman.XXXXXXXX.deb)
trap 'rm -- "$deb"' EXIT
download "$releases/download/$tag/${file/\~/.}" > "$deb"
printf '%s  %s\n' "$digest" "$deb" | sha256sum --check
metadata=$(dpkg-deb --show --showformat="\${Package} \${Version} \${Architecture}" "$deb")
[[ $metadata == "podman $version arm64" ]] ||
    die '软件包名称、版本或架构与发布信息不符。'
chmod 0644 "$deb"
export DEBIAN_FRONTEND=noninteractive
apt-get update
apt-get install -y --no-remove "$deb"
if [[ -d /run/systemd/system ]]; then
    systemctl daemon-reload
fi
/usr/bin/podman --version
