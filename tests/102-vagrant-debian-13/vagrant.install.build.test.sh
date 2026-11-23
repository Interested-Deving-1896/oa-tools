#!/usr/bin/env bash
set -euxo pipefail
export CMD_PATH="$(cd "$(dirname "$0")" && pwd)"
export PROJECT_NAME="${CMD_PATH##*/}"
echo "$PROJECT_NAME"

cd "$CMD_PATH/../.."
pwd
make
rsync -avzP ./coa/coa "$CMD_PATH/"
rsync -avzP ./oa/oa "$CMD_PATH/"
rsync -avzP ./coa/brain.d "$CMD_PATH/"

cd "$CMD_PATH"
echo "=== Install dependencies ==="
sudo apt-get update
sudo apt-get install -y \
    wget \
    curl \
    gnupg2 \
    software-properties-common \
    virtualbox

echo "=== Install Vagrant ==="
VAGRANT_VERSION="2.4.9"
wget -q "https://releases.hashicorp.com/vagrant/${VAGRANT_VERSION}/vagrant_${VAGRANT_VERSION}-1_amd64.deb"
sudo dpkg -i "vagrant_${VAGRANT_VERSION}-1_amd64.deb"

echo "=== Verify ==="
vagrant --version
VBoxManage --version
ls -al

# These services/modules exist only on some hosted runner images.
sudo systemctl stop libvirtd 2>/dev/null || true
sudo systemctl stop virtlogd 2>/dev/null || true
sudo modprobe -r kvm_amd 2>/dev/null || true
sudo modprobe -r kvm 2>/dev/null || true

vagrant up
vagrant ssh -c "uname -a"
vagrant ssh -c "/vagrant/oa --help"
vagrant ssh -c "/vagrant/coa --help"
vagrant ssh -c "cd /vagrant && sudo env PATH=/vagrant:\$PATH ./coa remaster --mode clone"
