# Docker's own packages replace these: installed together, apt refuses or mixes them.
omadeb-pkg-drop docker.io docker-compose docker-doc docker-buildx podman-docker containerd runc

omadeb-pkg-add docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin docker-ce-rootless-extras

# After docker-ce, so ufw-docker does not pull docker.io, which clashes with buildx.
omadeb-pkg-add ufw-docker
