# Some Debian installation methods have a broken APT configuration that prevents from installing packages.
# This script checks for that and tries to fix it by creating a new APT sources file in /etc/apt/sources.list.d/ with the correct Debian repositories.

if [ -f /etc/apt/sources.list.d/debian.sources ] || [ -f /etc/apt/sources.list.d/proxmox.sources ]; then
  echo "Found an APT sources file in /etc/apt/sources.list.d/"
else
  SOURCESLIST=/etc/apt/sources.list

  if ! grep -q "debian.org" $SOURCESLIST >/dev/null 2>&1; then

    echo "$SOURCESLIST does not have any debian.org references."
    if [ -f $SOURCESLIST ]; then
      echo "Renaming $SOURCESLIST to $SOURCESLIST.orig"
      sudo mv $SOURCESLIST $SOURCESLIST.orig
    fi

    DEBIANSOURCES=/etc/apt/sources.list.d/debian.sources
    CODENAME=$(. /etc/os-release && echo "$VERSION_CODENAME")
    if [ ! -f $DEBIANSOURCES ]; then
      echo "Creating $DEBIANSOURCES and adding the following:"
      cat <<EOF | sudo tee -a $DEBIANSOURCES
Types: deb
URIs: https://deb.debian.org/debian
Suites: $CODENAME $CODENAME-updates
Components: main non-free-firmware
Signed-By: /usr/share/keyrings/debian-archive-keyring.gpg

Types: deb
URIs: https://security.debian.org/debian-security
Suites: $CODENAME-security
Components: main non-free-firmware
Signed-By: /usr/share/keyrings/debian-archive-keyring.gpg
EOF
    fi
  fi
fi

# Ensure we have curl available, now that the sources work
if ! command -v curl &> /dev/null; then
  omadeb-pkg-add curl
fi

# Add Omakasui APT repositories: the keyring packages install the signing keys
# and the sources, then the channel is selected.
omadeb-refresh-apt "${OMADEB_CHANNEL:-stable}"
