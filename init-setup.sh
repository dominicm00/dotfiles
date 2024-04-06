if [ $(which dnf) ]; then
    sudo dnf install openssh git
    eval $(ssh-agent)
    sudo dnf install https://mirrors.rpmfusion.org/free/fedora/rpmfusion-free-release-$(rpm -E %fedora).noarch.rpm https://mirrors.rpmfusion.org/nonfree/fedora/rpmfusion-nonfree-release-$(rpm -E %fedora).noarch.rpm
    sudo dnf config-manager --enable fedora-cisco-openh264
fi

if [ ! -f ~/.ssh/id_ed25519 ]; then
    ssh-keygen -t ed25519 -q -N "" </dev/zero >/dev/null
fi

ssh-add >/dev/null
key=$(ssh-add -L)

echo ""
echo "Add the following key to your git forges:"
echo "${key}"
printf "Press enter to continue once added..."
read ans

cd
if [ ! -d ~/.dotfiles ]; then
    git clone git@git.sr.ht:~dominicm/dotfiles .dotfiles
fi
cd .dotfiles

echo "Initialized! Performing setup..."
./bin/dotfile setup
