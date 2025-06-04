install_external_deb () {
    command=$1
    link=$2

    dir="/tmp/dfinstall-${command}"
    mkdir "${dir}"
    wget "${link}" -O "${dir}/${command}.deb" >"$INFO"
    sudo apt install -y "${dir}/${command}.deb" >"$INFO"
    rm -rf "${dir}" >"$INFO"
}

install_external_rpm () {
    command=$1
    link=$2

    dir="/tmp/dfinstall-${command}"
    mkdir "${dir}"
    wget "${link}" -O "${dir}/${command}.rpm" >"$INFO"
    sudo dnf install -y "${dir}/${command}.rpm" >"$INFO"
    rm -rf "${dir}" >"$INFO"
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

    cargo install $package >"$INFO"
}

install_external_script () {
    command=$1
    link=$2
    p=$3

    if [ "$p" = "--sudo" ]; then
        shift 3
        curl -sS ${link} | sudo sh -s -- $@ >"$INFO"
    else
        shift 2
        curl -sS ${link} | sh -s -- $@ >"$INFO"
    fi
}

install_external_binary () {
    command=$1
    link=$2
    p=$3
    file="install-${command}"

    pushd /tmp > /dev/null || return
    wget $link -O $file
    chmod +x ./$file
    if [ "$p" = "--sudo" ]; then
        sudo ./$file >"$INFO"
    else
        ./$file >"$INFO"
    fi
    popd > /dev/null || return
}

install_nerd_font () {
    search_name=$1
    install_name=$2

    pushd "$DF_PROGRAM_REPOS/nerd-fonts" > /dev/null || return

    if [ "$3" = '--force' ]; then
        echo "${Yellow}Force installing ${install_name}${NC}"
        ./install.sh "${install_name}" >"$INFO"
    elif ! fc-list | grep "${search_name}">/dev/null; then
        echo "${Yellow}Nerd font ${install_name} not found; installing${NC}"
        ./install.sh "${install_name}" >"$INFO"
    fi

    popd > /dev/null || return
}

install_zsh_plugin () {
    plugin=$1
    link=$2

    dir=${ZSH_CUSTOM:-~/.oh-my-zsh/custom}/plugins

    if [ ! -d "$dir/$plugin" ]; then
        echo "${Yellow}Installing ZSH plugin ${plugin} ${NC}"
        git clone "$link" "${dir}/${plugin}" >"$INFO"
    else
        pushd "$dir/$plugin" >/dev/null
        git pull >"$INFO"
        popd >/dev/null
    fi
}
