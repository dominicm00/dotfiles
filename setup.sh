#!/usr/bin/env zsh

# Reset
NC='[0m'       # Text Reset

# Regular Colors
Black='[0;30m'        # Black
Red='[0;31m'          # Red
Green='[0;32m'        # Green
Yellow='[0;33m'       # Yellow
Blue='[0;34m'         # Blue
Purple='[0;35m'       # Purple
Cyan='[0;36m'         # Cyan
White='[0;37m'        # White

install_external_deb () {
    command=$1
    link=$2

    if ! [ -x "$(command -v ${command})" ]; then
        echo "${Yellow}${command} not found; installing${NC}"
        mkdir /tmp/dfinstall-${command}
        wget ${link} -O /tmp/dfinstall-${command}/${command}.deb
        sudo apt install -y ./${command}.deb
        rm -r /tmp/dfinstall
    fi
}

install_external_script () {
    command=$1
    link=$2

    if ! [ -x "$(command -v ${command})" ]; then
        echo "${Yellow}${command} not found; installing${NC}"
        curl -sS ${link} | sh
    fi
}

install_nerd_font () {
    search_name=$1
    install_name=$2

    if ! fc-list | grep "${search_name}">/dev/null; then
        echo "${Yellow}Nerd font ${install_name} not found; installing${NC}"
        cd ~/src/nerd-fonts
        ./install ${install_name}
    fi
}

link_config () {
    name=$1
    location=$2

    if [ -e ${location} -a ! -L ${location} ]; then
        echo "${Yellow}Backing up ${location}"
        mv -f ${location} ${location}-BACKUP
        ln -sf ~/.dotfiles/config/${name} ${location}
    fi
}

if [ ! -d ~/.dotfiles ]; then
    echo "${Red}~/.dotfiles directory does not exist${NC}"
    echo "Please run the ./init-setup script, or clone manually"
    exit 1
fi
cd ~/.dotfiles
mkdir -p ~/src

echo "${Green}Installing script tools${NC}"
sudo apt install -q -y multitail

# Symlink config
echo "${Green}Adding configurations${NC}"
link_config zshrc ~/.zshrc
link_config doom ~/.config/doom
link_config gitconfig ~/.gitconfig
link_config global-gitignore ~/.global-gitignore

# Packages
echo "${Green}Installing APT packages${NC}"
xargs sudo apt install -q -y <apt-packages.txt

if [ ! -d ~/.nvm ]; then
    echo "${Yellow}NVM is not installed; installing${NC}"
    curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.39.5/install.sh | bash
fi

export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"  # This loads nvm
nvm use node

if ! [ -x "$(command -v npm)" ]; then
    echo "${Yellow}NPM not detected; installing${NC}"
    nvm install node
fi

echo "${Green}Installing NPM packages${NC}"
xargs npm -g install <npm-packages.txt

echo "${Green}Installing flathub packages${NC}"
xargs flatpak install --noninteractive flathub <flatpak-packages.txt

# Services
echo "${Green}Enabling services${NC}"
sudo systemctl start syncthing@dominicm
sudo systemctl enable syncthing@dominicm

# External programs
echo "${Green}Installing external programs${NC}"
install_external_deb mullvad 'https://mullvad.net/download/app/deb/latest'
install_external_deb 1password 'https://downloads.1password.com/linux/debian/amd64/stable/1password-latest.deb'
install_external_script rustc 'https://sh.rustup.rs'

echo "${Green}Installing nerd fonts${NC}"
if [ ! -d ~/src/nerd-fonts ]; then
    echo "${Yellow}nerdfonts not found; installing${NC}"
    cd ~/src
    git clone --depth 1 https://github.com/ryanoasis/nerd-fonts.git
fi

install_nerd_font "Hack Nerd Font" "Hack"
install_nerd_font "FiraCode Nerd Font" "FiraCode"
fc-cache -fv >/dev/null

if [ ! -d ~/.config/emacs ]; then
    echo "${Yellow}Doom emacs not found; installing${NC}"
    git clone --depth 1 https://github.com/doomemacs/doomemacs ~/.config/emacs
fi

echo "${Green}Updating doom${NC}"
~/.config/emacs/bin/doom sync

echo "${Green}Installation done!${NC}"
echo "Read and apply post-installation steps in ${Yellow}System.org${NC} if needed."
echo "If this is your first install, it's recommended to log out before proceeding."
