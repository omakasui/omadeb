# Omadeb commands for login shells, installed as /etc/profile.d/omadeb.sh.
# /etc/profile resets PATH, dropping what environment.d set for the session.
# Read by every user: it acts only for those with an Omadeb checkout.
if [ -d "$HOME/.local/share/omadeb/bin" ]; then
  OMADEB_PATH="$HOME/.local/share/omadeb"
  export OMADEB_PATH

  for _omadeb_dir in /usr/lib/omadeb/bin "$OMADEB_PATH/bin"; do
    case ":$PATH:" in
      *":$_omadeb_dir:"*) ;;
      *) PATH="$_omadeb_dir:$PATH" ;;
    esac
  done
  unset _omadeb_dir

  case ":$PATH:" in
    *":$HOME/.local/bin:"*) ;;
    *) PATH="$PATH:$HOME/.local/bin" ;;
  esac
  export PATH
fi
