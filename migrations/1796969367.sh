echo "Take the Docker settings from omadeb-docker"

if ! omadeb-pkg-present docker-ce; then
  exit 0
fi

set -e

if ! omadeb-pkg-present omadeb-docker; then
  # On its first install omadeb-docker starts Docker from its socket instead of at
  # boot. A docker.service enabled before stays enabled: containers with a restart
  # policy keep starting at boot.
  service_was_enabled=false
  if systemctl is-enabled --quiet docker.service 2>/dev/null; then
    service_was_enabled=true
  fi

  # --force-confold keeps a daemon.json the user changed; an unchanged one is the
  # same file the package ships. Its recommends are already installed.
  omadeb-apt -y --no-install-recommends \
    -o Dpkg::Options::=--force-confdef -o Dpkg::Options::=--force-confold \
    install omadeb-docker

  if [[ $service_was_enabled == true ]]; then
    sudo systemctl enable docker.service >/dev/null 2>&1 || true
  fi
fi

# The resolved drop-in of earlier versions stays: omadeb-docker ships no DNS
# settings, and a daemon.json from then, kept by --force-confold, still sends
# containers to the stub listener it opens.
