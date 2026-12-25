# Podman for Debian 13 arm64

面向 Debian 13（Trixie）arm64 和 Raspberry Pi OS 64 位 Trixie 的非官方软件包。包含 Podman 本机引擎、Quadlet 系统和用户生成器、systemd 单元。运行时和网络组件由 Debian 提供。

从 [Releases](https://github.com/dream10201/podman-debian-arm64/releases/latest) 下载同一版本的 `.deb` 和 `SHA256SUMS`，在两个文件所在的空目录中以 root 执行以下命令。

```sh
sha256sum -c SHA256SUMS &&
apt-get update &&
apt-get install ./podman_*_arm64.deb &&
systemctl daemon-reload &&
podman --version
```

软件包名为 `podman`，会替换 Debian 的同名包。后续版本通过 GitHub Releases 分发。已有容器请先查看 [Podman 发布说明](https://github.com/podman-container-tools/podman/releases)。

GitHub Actions 每天检查上游稳定版。新版本通过安装、Quadlet 生成和本地容器运行测试后发布。
