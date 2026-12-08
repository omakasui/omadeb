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
sudo apt-get -o DPkg::Lock::Timeout=600 update >/dev/null
sudo apt-get -o DPkg::Lock::Timeout=600 install -y git >/dev/null

if ! command -v git &>/dev/null; then
  echo -e "\e[31mgit could not be installed: check that APT can install packages (sudo apt-get install git).\e[0m"
  exit 1
fi

# Use custom repo if specified, otherwise use default
OMADEB_REPO="${OMADEB_REPO:-omakasui/omadeb}"

# Use custom brand if specified, otherwise use default
OMADEB_BRAND="${OMADEB_BRAND:-Omadeb}"

echo -e "\nCloning $OMADEB_BRAND from: https://github.com/${OMADEB_REPO}.git"
rm -rf ~/.local/share/omadeb
if ! git clone https://github.com/$OMADEB_REPO.git ~/.local/share/omadeb >/dev/null; then
  echo -e "\e[31mCould not clone https://github.com/${OMADEB_REPO}.git\e[0m"
  exit 1
fi

# Use custom branch if instructed, otherwise default to main
OMADEB_REF="${OMADEB_REF:-main}"
echo -e "\e[32mUsing branch: $OMADEB_REF\e[0m"
cd ~/.local/share/omadeb
if ! git fetch origin "${OMADEB_REF}" || ! git checkout "${OMADEB_REF}"; then
  echo -e "\e[31mBranch ${OMADEB_REF} not found in ${OMADEB_REPO}\e[0m"
  exit 1
fi
cd -

# Set channel based on branch: dev and the release candidate (rc) use the dev
# packages, everything else uses stable.
if [[ $OMADEB_REF == "dev" || $OMADEB_REF == "rc" ]]; then
  export OMADEB_CHANNEL=dev
else
  export OMADEB_CHANNEL=stable
fi

echo -e "\nInstallation starting..."
source ~/.local/share/omadeb/install.sh
