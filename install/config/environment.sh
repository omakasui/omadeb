# Omadeb's own variables live in files named after it, so replacing ~/.bashrc
# or an app config never loses the omadeb commands.
install -D -m 0644 "$OMADEB_PATH/default/environment.d/10-omadeb.conf" ~/.config/environment.d/10-omadeb.conf
sudo install -D -m 0644 "$OMADEB_PATH/default/profile.d/omadeb.sh" /etc/profile.d/omadeb.sh
