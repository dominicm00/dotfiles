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
        dir="/tmp/dfinstall-${command}"
        mkdir "${dir}"
        wget "${link}" -O "${dir}/${command}.deb"
        sudo apt install -y "${dir}/${command}.deb"
        rm -rf "${dir}"
    fi
}

install_cargo () {
    command=$1
    package=${2:-$command}

    if ! [ -x "$(command -v ${command})" ]; then
        echo "${Yellow}${command} not found; building from cargo${NC}"
        cargo install $command
    fi
}

install_external_script () {
    command=$1
    link=$2
    p=$3

    if ! [ -x "$(command -v ${command})" ]; then
        echo "${Yellow}${command} not found; installing${NC}"
        if [ $p = "--sudo" ]; then
            curl -sS ${link} | sudo sh
        else
            curl -sS ${link} | sh
        fi
    fi
}

install_nerd_font () {
    search_name=$1
    install_name=$2

    if ! fc-list | grep "${search_name}">/dev/null; then
        echo "${Yellow}Nerd font ${install_name} not found; installing${NC}"
        cd ~/src/nerd-fonts
        ./install.sh ${install_name}
    fi
}

install_zsh_plugin () {
    plugin=$1
    link=$2

    dir=${ZSH_CUSTOM:-~/.oh-my-zsh/custom}/plugins

    if [ ! -d $dir/$plugin ]; then
        echo "${Green}Installing ZSH plugin ${plugin} ${NC}"
        git clone "$link" "${dir}/${plugin}"
    fi
}

link_config () {
    name=$1
    location=$2

    if [ -e ${location} -a ! -L ${location} ]; then
        echo "${Yellow}Backing up ${location} ${NC}"
        mv -f ${location} ${location}-BACKUP
    fi
    mkdir -p "$(dirname ${location})"
    ln -sf ~/.dotfiles/config/${name} ${location}
}

user_confirmation () {
    default_prompt="Continue?"
    prompt=${2:-$default_prompt}
    confirmed=2

    printf "${prompt} [y/N]: "

    while [ $confirmed == 2 ]; do
        read -r option
        case $option in
            [yY] ) confirmed=1 ;;
            [nN] ) confirmed=0 ;;
        esac

        if [ $confirmed == 2 ]; then
            printf "Please enter [y/N]: "
        fi
    done

    return $confirmed
}

USER=$(whoami)

# Check common issues

if [ ! $(which apt) ]; then
    echo "${Red}apt not found; this script only supports Ubuntu-based systems${NC}"
    exit 1
fi

if [ $USER != "dominicm" ]; then
    echo "${Yellow}The current user is not 'dominicm'{NC}"
    if [ ! $(user_confirmation) ]; then
        exit 0
    fi
fi

if [ ! -d ~/.dotfiles ]; then
    echo "${Red}~/.dotfiles directory does not exist${NC}"
    echo "Please run the ./init-setup script, or clone manually"
    exit 1
fi

cd ~/.dotfiles
mkdir -p ~/src


echo "${Green}Installing script tools${NC}"
sudo apt install -q -y multitail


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

echo "${Green}Installing cargo packages${NC}"
install_cargo zellij

if [ ! -f ~/.oh-my-zsh/oh-my-zsh.sh ]; then
    echo "${Yellow}oh-my-zsh not detected; installing${NC}"
    rm -rf ~/.oh-my-zsh
    RUNZSH=no KEEP_ZSHRC=yes \
        sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
fi

# Symlink config
echo "${Green}Adding configurations${NC}"
link_config zshrc ~/.zshrc
link_config doom ~/.config/doom
link_config gitconfig ~/.gitconfig
link_config global-gitignore ~/.global-gitignore
link_config alacritty.yml ~/.config/alacritty/alacritty.yml
link_config profile ~/.profile

# Services
echo "${Green}Enabling services${NC}"
sudo systemctl start syncthing@${USER}
sudo systemctl enable syncthing@${USER}

# External programs
echo "${Green}Installing external programs${NC}"
install_external_deb mullvad 'https://mullvad.net/download/app/deb/latest'
install_external_deb 1password 'https://downloads.1password.com/linux/debian/amd64/stable/1password-latest.deb'
install_external_script rustc 'https://sh.rustup.rs'
install_zsh_plugin zsh-autosuggestions 'https://github.com/zsh-users/zsh-autosuggestions'
install_zsh_plugin zsh-syntax-highlighting 'https://github.com/zsh-users/zsh-syntax-highlighting.git'
install_external_script starship 'https://starship.rs/install.sh' --sudo
install_external_script fly 'https://fly.io/install.sh'

# Nerd fonts
echo "${Green}Installing nerd fonts${NC}"
if [ ! -d ~/src/nerd-fonts ]; then
    echo "${Yellow}nerdfonts not found; installing${NC}"
    cd ~/src
    git clone --depth 1 https://github.com/ryanoasis/nerd-fonts.git
fi

install_nerd_font "Hack Nerd Font" "Hack"
install_nerd_font "FiraCode Nerd Font" "FiraCode"
install_nerd_font "Symbols Nerd Font Mono" "NerdFontsSymbolsOnly"
fc-cache -fv >/dev/null

# Emacs
if [ ! -x "$(command -v emacs)" ]; then
    echo "${Yellow}Emacs not found; building${NC}"
    cd ~/src
    git clone --depth 1 -b emacs-29 https://git.savannah.gnu.org/git/emacs.git
    cd emacs
    ./autogen.sh
    ./configure --with-json --with-tree-sitter --with-x-toolkit=gtk3 --with-native-compilation=aot
    make -j24
    sudo make install
fi

if [ ! -d ~/.config/emacs ]; then
    echo "${Yellow}Doom emacs not found; installing${NC}"
    git clone --depth 1 https://github.com/doomemacs/doomemacs ~/.config/emacs
    echo "n" | ~/.config/emacs/bin/doom install
fi

echo "${Green}Updating doom${NC}"
~/.config/emacs/bin/doom sync

if [ -f /usr/bin/zsh ] && [ $(getent passwd $LOGNAME | cut -d: -f7) != "/usr/bin/zsh" ]; then
    echo "${Yellow}Changing login shell to ZSH${NC}"
    chsh -s /usr/bin/zsh
fi

echo "${Green}Installation done!${NC}"
echo "Read and apply post-installation steps in ${Yellow}System.org${NC} if needed."
echo "If this is your first install, it's recommended to log out before proceeding."
