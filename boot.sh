#!/bin/bash

set -o pipefail

ascii_art='
 ▄██████▄    ▄▄▄▄███▄▄▄▄      ▄████████ ████████▄     ▄████████ ▀█████████▄
███    ███ ▄██▀▀▀███▀▀▀██▄   ███    ███ ███   ▀███   ███    ███   ███    ███
███    ███ ███   ███   ███   ███    ███ ███    ███   ███    █▀    ███    ███
███    ███ ███   ███   ███   ███    ███ ███    ███  ▄███▄▄▄      ▄███▄▄▄██▀
███    ███ ███   ███   ███ ▀███████████ ███    ███ ▀▀███▀▀▀     ▀▀███▀▀▀██▄
███    ███ ███   ███   ███   ███    ███ ███    ███   ███    █▄    ███    ██▄
███    ███ ███   ███   ███   ███    ███ ███   ▄███   ███    ███   ███    ███
 ▀██████▀   ▀█   ███   █▀    ███    █▀  ████████▀    ██████████ ▄█████████▀
'
clear
echo -e "\n$ascii_art\n"

# Some Debian installs (netinst without a network mirror) have no Debian
# sources: git cannot be installed until they exist. Same repair as
# install/helpers/mirror.sh, which boot.sh cannot run before the clone.
if [[ ! -f /etc/apt/sources.list.d/debian.sources && ! -f /etc/apt/sources.list.d/proxmox.sources ]] &&
  ! grep -qs "debian.org" /etc/apt/sources.list; then
  codename=$(. /etc/os-release && echo "$VERSION_CODENAME")

  if [[ -f /etc/apt/sources.list ]]; then
    sudo mv /etc/apt/sources.list /etc/apt/sources.list.orig
  fi

  sudo tee /etc/apt/sources.list.d/debian.sources >/dev/null <<EOF
Types: deb
URIs: https://deb.debian.org/debian
Suites: $codename $codename-updates
Components: main non-free-firmware
Signed-By: /usr/share/keyrings/debian-archive-keyring.gpg

Types: deb
URIs: https://security.debian.org/debian-security
Suites: $codename-security
Components: main non-free-firmware
Signed-By: /usr/share/keyrings/debian-archive-keyring.gpg
EOF
fi

# unattended-upgrades can hold the package lock for minutes after boot.
echo "Installing git: this waits if the system is still installing updates..."

# PackageKit holds two more locks after login, which apt does not wait for.
for _ in {1..300}; do
  if ! sudo lslocks --noheadings --raw --output PATH | grep -xE "/var/(lib/apt/lists|cache/apt/archives)/lock" >/dev/null; then
    break
  fi

  sleep 2
done

sudo apt-get -o DPkg::Lock::Timeout=600 update >/dev/null
sudo apt-get -o DPkg::Lock::Timeout=600 install -y git >/dev/null

if ! command -v git &>/dev/null; then
  echo -e "\e[31mgit could not be installed: check that APT can install packages (sudo apt-get install git).\e[0m"
  exit 1
fi

OMADEB_REPO="${OMADEB_REPO:-omakasui/omadeb}"

OMADEB_BRAND="${OMADEB_BRAND:-Omadeb}"

echo -e "\nCloning $OMADEB_BRAND from: https://github.com/${OMADEB_REPO}.git"
rm -rf ~/.local/share/omadeb
if ! git clone https://github.com/$OMADEB_REPO.git ~/.local/share/omadeb >/dev/null; then
  echo -e "\e[31mCould not clone https://github.com/${OMADEB_REPO}.git\e[0m"
  exit 1
fi

OMADEB_REF="${OMADEB_REF:-main}"
echo -e "\e[32mUsing branch: $OMADEB_REF\e[0m"
cd ~/.local/share/omadeb
if ! git fetch origin "${OMADEB_REF}" || ! git checkout "${OMADEB_REF}"; then
  echo -e "\e[31mBranch ${OMADEB_REF} not found in ${OMADEB_REPO}\e[0m"
  exit 1
fi
cd -

# dev and rc use the dev packages, other branches stable; OMADEB_CHANNEL wins.
if [[ -n ${OMADEB_CHANNEL:-} ]]; then
  export OMADEB_CHANNEL
elif [[ $OMADEB_REF == "dev" || $OMADEB_REF == "rc" ]]; then
  export OMADEB_CHANNEL=dev
else
  export OMADEB_CHANNEL=stable
fi

echo -e "\nInstallation starting..."
source ~/.local/share/omadeb/install.sh
