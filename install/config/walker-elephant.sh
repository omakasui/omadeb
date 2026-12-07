# Ensure Walker service is started automatically on boot
mkdir -p ~/.config/autostart/
cp $OMADEB_PATH/default/walker/walker.desktop ~/.config/autostart/

# And is restarted if it crashes or is killed
mkdir -p ~/.config/systemd/user/app-walker@autostart.service.d/
cp $OMADEB_PATH/default/walker/restart.conf ~/.config/systemd/user/app-walker@autostart.service.d/restart.conf

# Link the visual theme menu config
mkdir -p ~/.config/elephant/menus
ln -snf $OMADEB_PATH/default/elephant/omadeb_themes.lua ~/.config/elephant/menus/omadeb_themes.lua
ln -snf $OMADEB_PATH/default/elephant/omadeb_background_selector.lua ~/.config/elephant/menus/omadeb_background_selector.lua
