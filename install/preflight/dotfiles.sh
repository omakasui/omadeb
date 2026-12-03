# Asked up front, so the rest of the install runs unattended. OMADEB_DOTFILES
# skips the question: all, none, or a comma-separated list of apps.
# The list mirrors /usr/share/omadeb-configs/apps, not installed yet at this point.
if [[ -z ${OMADEB_DOTFILES:-} ]]; then
  dotfiles_all="Use the Omadeb configs (recommended)"
  dotfiles_some="Only for some apps"
  dotfiles_none="None: I manage my dotfiles"

  case "$(gum choose --header "Omadeb configs: thin files in home that include the defaults" "$dotfiles_all" "$dotfiles_some" "$dotfiles_none")" in
  "$dotfiles_some")
    OMADEB_DOTFILES=$(gum choose --no-limit --header "Apps that get the Omadeb configs (space to select)" \
      bash alacritty kitty tmux git xcompose starship opencode fastfetch btop ghostty imv zellij | paste -sd ,)
    OMADEB_DOTFILES="${OMADEB_DOTFILES:-none}"
    ;;
  "$dotfiles_none") OMADEB_DOTFILES=none ;;
  *) OMADEB_DOTFILES=all ;;
  esac

  unset dotfiles_all dotfiles_some dotfiles_none
fi

export OMADEB_DOTFILES
