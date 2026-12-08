echo "Keep the login screen in the gdm dconf database and restore gdm3's greeter file"

greeter=/etc/gdm3/greeter.dconf-defaults
original=/usr/share/gdm/greeter.dconf-defaults

# Earlier installs copied the login settings over gdm3's file, which gdm3
# manages with ucf: an upgrade that changes it stops on a question.
if [[ -f $original ]] && grep -qs "/usr/share/pixmaps/omadeb/" "$greeter"; then
  mkdir -p ~/.local/state/omadeb/backups
  cp "$greeter" ~/.local/state/omadeb/backups/greeter.dconf-defaults

  if [[ ! -f /etc/dconf/db/gdm.d/96-omadeb-theme ]]; then
    omadeb-refresh-gdm
  fi

  sudo cp "$original" "$greeter"
fi

# The greeter reads the gdm system database only through a profile in /etc.
if [[ -d /etc/dconf/db/gdm.d ]]; then
  omadeb-gdm-profile
  sudo dconf update
fi
