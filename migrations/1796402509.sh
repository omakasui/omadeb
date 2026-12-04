echo "Show the Omadeb login screen on Debian too"

# Debian's greeter reads the Debian-gdm dconf profile, which the first 2.0
# release candidate left without the gdm system database.
if [[ -f /etc/dconf/db/gdm.d/96-omadeb-theme ]]; then
  omadeb-gdm-profile
  sudo dconf update
fi
