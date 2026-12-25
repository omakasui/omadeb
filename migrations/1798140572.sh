echo "Set up the firewall where a release candidate left it off"

# Its installer looked for the ufw command, which Debian keeps out of the users'
# PATH, and skipped the setup. The LocalSend rule says whether it ever ran.
if grep -qs "Starting: firewall" /var/log/omadeb-install.log && ! sudo grep -q 53317 /etc/ufw/user.rules; then
  bash "$OMADEB_PATH/install/config/firewall.sh"
fi
