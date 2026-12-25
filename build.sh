#!/bin/bash
set -euo pipefail

[[ $(dpkg --print-architecture) == arm64 ]]
[[ $1 =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ ]]
cd upstream
git config --global --add safe.directory "$PWD"
cp -r ../debian .
cp LICENSE debian/copyright
cat > debian/changelog <<CHANGELOG
podman (${1#v}-1~deb13u1) trixie; urgency=medium

  * Build upstream $1 for Debian 13 arm64.

 -- dream10201 <20334372+dream10201@users.noreply.github.com>  $(git log -1 --format=%cD)
CHANGELOG

export DEBIAN_FRONTEND=noninteractive
apt-get update -qq
apt-get build-dep -y --no-install-recommends ./
dpkg-buildpackage -b -us -uc -nc
cd ..
mkdir dist
for package in podman_*_arm64.deb; do
    mv "$package" "dist/${package/\~/.}"
done
cd dist
dpkg-deb --info ./*.deb
sha256sum ./*.deb > SHA256SUMS
