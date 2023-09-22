ssh-keygen -t ed25519 -q -N "" </dev/zero >/dev/null
ssh-add >/dev/null

key=$(ssh-add -L)

echo ""
echo "Add the following key to your git forges:"
echo "${key}"
echo "Press enter to continue once added..."
read ans

cd
git clone git@git.sr.ht:~dominicm/dotfiles .dotfiles
cd .dotfiles

echo "Installing ZSH"
sudo apt install zsh
chsh --shell "/usr/bin/zsh"

echo "Initialized! Log out and then log back in before completing the install."
