# Walker starts with the session and restarts when it crashes.
mkdir -p ~/.config/autostart/
cp $OMADEB_PATH/default/walker/walker.desktop ~/.config/autostart/

mkdir -p ~/.config/systemd/user/app-walker@autostart.service.d/
cp $OMADEB_PATH/default/walker/restart.conf ~/.config/systemd/user/app-walker@autostart.service.d/restart.conf

elephant service enable
systemctl --user start elephant.service

mkdir -p ~/.config/elephant/menus
ln -snf $OMADEB_PATH/default/elephant/omadeb_themes.lua ~/.config/elephant/menus/omadeb_themes.lua
ln -snf $OMADEB_PATH/default/elephant/omadeb_background_selector.lua ~/.config/elephant/menus/omadeb_background_selector.lua
