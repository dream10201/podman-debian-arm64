#!/bin/bash
set -euo pipefail

cd /dist
sha256sum --check SHA256SUMS
export DEBIAN_FRONTEND=noninteractive
apt-get update -qq
apt-get install -y --no-install-recommends ./*.deb busybox-static
[[ $(podman --version) == "podman version ${1#v}" ]]
[[ $(dpkg-query -W -f='${Architecture}' podman) == arm64 ]]

mkdir -p /etc/containers/systemd /run/quadlet-test
printf '[Container]\nImage=localhost/probe:latest\n' > /etc/containers/systemd/probe.container
/usr/lib/systemd/system-generators/podman-system-generator /run/quadlet-test
grep '^ExecStart=/usr/bin/podman ' /run/quadlet-test/probe.service
test -x /usr/lib/systemd/user-generators/podman-user-generator

podman --cgroup-manager=cgroupfs info
tar -C /usr -cf - bin/busybox | podman --cgroup-manager=cgroupfs import - localhost/probe:latest
podman --cgroup-manager=cgroupfs run --rm --cgroups=disabled --network=none \
    localhost/probe:latest /bin/busybox echo ok | grep -Fx ok
