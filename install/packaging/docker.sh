# Docker's own packages replace these: installed together, apt refuses or mixes them.
omadeb-pkg-drop docker.io docker-compose docker-doc docker-buildx podman-docker containerd runc

# docker-ce first, so the docker-ce | docker.io dependency of omadeb-docker and
# ufw-docker never picks docker.io, which clashes with buildx. omadeb-docker
# recommends buildx, compose, lazydocker and ufw-docker, and holds the daemon
# settings; no docker group (see omadeb-sudo-docker).
omadeb-pkg-add docker-ce docker-ce-cli containerd.io
omadeb-pkg-add omadeb-docker
