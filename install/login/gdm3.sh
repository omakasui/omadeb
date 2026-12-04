# Use Wayland by default
sudo sed -i 's/^#WaylandEnable=false/WaylandEnable=true/' /etc/gdm3/custom.conf

# Enable GDM3 service
sudo systemctl enable gdm3

# The Omadeb logo and background on the login screen.
omadeb-refresh-gdm

sudo glib-compile-schemas /usr/share/glib-2.0/schemas/