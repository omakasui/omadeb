# Identification shortcuts, added to the thin ~/.XCompose written by omadeb-configs.
# Without one the user manages the file: leave it alone.
if [[ -f ~/.XCompose ]] && ! grep -q '^<Multi_key> <space> <n>' ~/.XCompose; then
  tee -a ~/.XCompose >/dev/null <<EOT

# Identification
<Multi_key> <space> <n> : "$OMADEB_USER_NAME"
<Multi_key> <space> <e> : "$OMADEB_USER_EMAIL"
EOT
fi

# Refresh XCompose
omadeb-restart-xcompose
