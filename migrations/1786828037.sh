echo "Refresh configs updated for the 1.4.1 alignment"

omadeb-refresh-config alacritty/alacritty.toml
omadeb-refresh-config fastfetch/config.jsonc
omadeb-refresh-tmux
omadeb-refresh-config imv/config

echo "Copy hooks and extension examples"
mkdir -p ~/.config/omadeb
cp -r $OMADEB_PATH/config/omadeb/* ~/.config/omadeb/
