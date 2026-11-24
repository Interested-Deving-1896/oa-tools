#!/usr/bin/env bash
set -euxo pipefail

CMD_PATH="$(cd -- "$(dirname -- "$0")" && pwd)"
PROJECT_ROOT="$(cd "$CMD_PATH/../.." && pwd)"
PROJECT_NAME="${CMD_PATH##*/}"
ARCHIVE="$CMD_PATH/oa-tools-test.tar.gz"

echo "=== Build ${PROJECT_NAME} ==="
cd "$PROJECT_ROOT"
make
test -x ./coa/coa
test -x ./oa/oa
test -d ./coa/brain.d
tar -czf "$ARCHIVE" -C "$PROJECT_ROOT" coa/coa coa/brain.d oa/oa

echo "=== Install host dependencies ==="
sudo apt-get update
sudo apt-get install -y wget curl gnupg2 software-properties-common virtualbox

echo "=== Install Vagrant ==="
VAGRANT_VERSION="2.4.9"
wget -q "https://releases.hashicorp.com/vagrant/${VAGRANT_VERSION}/vagrant_${VAGRANT_VERSION}-1_amd64.deb"
sudo dpkg -i "vagrant_${VAGRANT_VERSION}-1_amd64.deb"

vagrant --version
VBoxManage --version
cd "$CMD_PATH"

# Hosted runners may not provide the VirtualBox guest-additions filesystem
# (vboxsf). Transfer the test payload over Vagrant's SSH transport instead.
sudo systemctl stop libvirtd 2>/dev/null || true
sudo systemctl stop virtlogd 2>/dev/null || true
sudo modprobe -r kvm_amd 2>/dev/null || true
sudo modprobe -r kvm 2>/dev/null || true

vagrant up
vagrant upload "$ARCHIVE" /tmp/oa-tools-test.tar.gz
vagrant ssh -c "sudo install -d -m 0755 /opt/oa-tools-test /etc/oa-tools.d/brain.d && sudo tar -xzf /tmp/oa-tools-test.tar.gz -C /opt/oa-tools-test && sudo cp -a /opt/oa-tools-test/coa/brain.d/. /etc/oa-tools.d/brain.d/ && sudo chmod 0755 /opt/oa-tools-test/oa/oa /opt/oa-tools-test/coa/coa"
vagrant ssh -c "uname -a"
vagrant ssh -c "sudo /opt/oa-tools-test/oa/oa --help"
vagrant ssh -c "sudo /opt/oa-tools-test/coa/coa --help"
vagrant ssh -c "sudo env PATH=/opt/oa-tools-test/oa:/opt/oa-tools-test/coa:\$PATH /opt/oa-tools-test/coa/coa remaster --mode clone"
