install_external_deb () {
    command=$1
    link=$2

    dir="/tmp/dfinstall-${command}"
    mkdir "${dir}"
    wget "${link}" -O "${dir}/${command}.deb"
    sudo apt install -y "${dir}/${command}.deb"
    rm -rf "${dir}"
}

install_external_rpm () {
    command=$1
    link=$2

    dir="/tmp/dfinstall-${command}"
    mkdir "${dir}"
    wget "${link}" -O "${dir}/${command}.rpm"
    sudo dnf install -y "${dir}/${command}.rpm"
    rm -rf "${dir}"
}

install_external_package () {
    command=$1
    apt_link=$2
    rpm_link=$3

    case $DF_PACKAGE_MANAGER in
        "apt" ) install_external_deb $command $apt_link ;;
        "dnf" ) install_external_rpm $command $rpm_link ;;
    esac
}

install_cargo () {
    command=$1
    package=${2:-$command}

    cargo install $package
}

install_external_script () {
    command=$1
    link=$2
    p=$3

    if [ "$p" = "--sudo" ]; then
        curl -sS ${link} | sudo sh
    else
        curl -sS ${link} | sh
    fi
}

install_external_binary () {
    command=$1
    link=$2
    p=$3
    file=$(echo $link | sed 's:.*/::')

    pushd /tmp > /dev/null || return
    wget $link
    chmod +x ./$file
    if [ "$p" = "--sudo" ]; then
        sudo ./$file
    else
        ./$file
    fi
    popd > /dev/null || return
}

install_nerd_font () {
    search_name=$1
    install_name=$2

    pushd "$DF_PROGRAM_REPOS/nerd-fonts" > /dev/null || return

    if [ "$3" = '--force' ]; then
        echo "${Yellow}Force installing ${install_name}${NC}"
        ./install.sh "${install_name}"
    elif ! fc-list | grep "${search_name}">/dev/null; then
        echo "${Yellow}Nerd font ${install_name} not found; installing${NC}"
        ./install.sh "${install_name}"
    fi

    popd > /dev/null || return
}

install_zsh_plugin () {
    plugin=$1
    link=$2

    dir=${ZSH_CUSTOM:-~/.oh-my-zsh/custom}/plugins

    if [ ! -d "$dir/$plugin" ]; then
        echo "${Yellow}Installing ZSH plugin ${plugin} ${NC}"
        git clone "$link" "${dir}/${plugin}"
    fi
}
