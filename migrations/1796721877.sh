echo "Give Docker containers a working DNS where systemd-resolved is not running"

# Containers were pointed at resolved's stub on the Docker bridge, which only
# exists while systemd-resolved runs. Only the file setup-docker wrote changes.
daemon_json=/etc/docker/daemon.json
written_by_setup='{
    "log-driver": "json-file",
    "log-opts": { "max-size": "10m", "max-file": "5" },
    "dns": ["172.17.0.1"],
    "bip": "172.17.0.1/16"
}'

if [[ -f $daemon_json ]] && ! systemctl is-active --quiet systemd-resolved && [[ $(<"$daemon_json") == "$written_by_setup" ]]; then
  sudo sed -i '/"dns": \["172.17.0.1"\],/d' "$daemon_json"

  if systemctl is-active --quiet docker.service; then
    sudo systemctl restart docker.service
  fi
fi
