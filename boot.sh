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
