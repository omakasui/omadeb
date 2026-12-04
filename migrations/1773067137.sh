echo "Fix ctrl+alt+t not opening default terminal"

if dconf dump /org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/ | grep -A 3 "binding='<Control><Alt>t'" | grep -q "command='x-terminal-emulator'"; then
  omadeb-gnome-keybinding-drop 'Default Terminal'
  omadeb-gnome-keybinding-add 'Default Terminal' "xdg-terminal-exec" '<Control><Alt>t'
fi