echo "Point GNOME shortcuts at the renamed Omadeb commands"

# Old name, new name. The old names are gone: a shortcut or hook still using one fails.
RENAMES=(
  "omadeb-install-vscode|omadeb-install-editor vscode"
  "omadeb-install-doom-emacs|omadeb-install-editor emacs"
  "omadeb-install-ollama|omadeb-install-ai-ollama"
  "omadeb-remove-ollama|omadeb-remove-ai-ollama"
  "omadeb-setup-sudoless-docker|omadeb-setup-security-sudoless-docker"
  "omadeb-remove-sudoless-docker|omadeb-remove-security-sudoless-docker"
  "omadeb-restart-pipewire|omadeb-restart-audio"
  "omadeb-brightness-apple-display|omadeb-brightness-display-apple"
  "omadeb-dev-benchmark|omadeb-dev-benchmark-cli"
  "omadeb-setup-dns|omadeb-dns"
  "omadeb-system-logout|omadeb-system logout"
  "omadeb-system-reboot|omadeb-system reboot"
  "omadeb-system-shutdown|omadeb-system shutdown"
)

# A whole command name only: omadeb-dev-benchmark must not match omadeb-dev-benchmark-cli.
rename_commands() {
  local text="$1"
  local rename=""
  local old=""
  local new=""

  for rename in "${RENAMES[@]}"; do
    old=${rename%%|*}
    new=${rename#*|}
    text=$(sed -E "s/(^|[^a-z0-9-])$old([^a-z0-9-]|\$)/\\1$new\\2/g" <<<"$text")
  done

  echo "$text"
}

uses_old_name() {
  local file="$1"
  local rename=""

  for rename in "${RENAMES[@]}"; do
    # Comments don't count: the shipped menu extension shows old names in examples.
    if grep -vE '^[[:space:]]*#' "$file" | grep -qE "(^|[^a-z0-9-])${rename%%|*}([^a-z0-9-]|\$)"; then
      return 0
    fi
  done

  return 1
}

KEYBINDINGS_KEY=/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings

if command -v dconf >/dev/null 2>&1; then
  for path in $(dconf read "$KEYBINDINGS_KEY" | grep -oE "'[^']+'" | tr -d "'"); do
    command=$(dconf read "${path}command")
    [[ -n $command ]] || continue

    renamed=$(rename_commands "$command")
    if [[ $renamed != "$command" ]]; then
      dconf write "${path}command" "$renamed"
    fi
  done
fi

# Hooks and menu extensions are the user's own: named, not rewritten.
for file in "$HOME"/.config/omadeb/hooks/* "$HOME"/.config/omadeb/hooks/*.d/* "$HOME"/.config/omadeb/extensions/*; do
  [[ -f $file && $file != *.sample ]] || continue

  if uses_old_name "$file"; then
    echo -e "\e[33m${file/#$HOME/\~} calls an Omadeb command that was renamed: see omadeb commands for the new name.\e[0m"
  fi
done
