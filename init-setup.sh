if [ ! -f ~/.ssh/id_ed25519 ]; then
    ssh-keygen -t ed25519 -q -N "" </dev/zero >/dev/null
    ssh-add >/dev/null
fi

key=$(ssh-add -L)

echo ""
echo "Add the following key to your git forges:"
echo "${key}"
printf "Press enter to continue once added..."
read ans

cd
git clone git@git.sr.ht:~dominicm/dotfiles .dotfiles
cd .dotfiles

echo "Initialized! Performing setup..."
./setup.sh
