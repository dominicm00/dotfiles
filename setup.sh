cd ~/.dotfiles
xargs sudo apt-get install -q -y <apt-packages.txt
xargs flatpak install --noninteractive flathub <flatpak-packages.txt

# Services
sudo systemctl start syncthing@dominicm
sudo systemctl enable syncthing@dominicm

#mkdir /tmp/dfinstall && cd /tmp/dfinstall
#wget --content-disposition https://mullvad.net/download/app/deb/latest -O mullvad.deb
#sudo apt install -y ./mullvad.deb
#cd && rm -r /tmp/dfinstall
