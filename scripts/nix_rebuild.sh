#!/usr/bin/env bash

set -e
pushd $HOME/.config/nixos/

# make changes
nvim flake.nix
alejandra . &>/dev/null

echo -e "\n\e[1m - - - - - - - - Changes - - - - - - - -\e[0m\n"

# show changes
git diff -U0 "**.*"

git add .

echo -e "\n\e[1m - - - - - - - Rebuilding - - - - - - -\e[0m\n"

# rebuild
echo "NixOS Rebuilding..."
#sudo nixos-rebuild switch &>nixos-switch.log || (
# cat nixos-switch.log | grep --color error && false)

sudo nixos-rebuild switch --flake $HOME/.config/nixos/#ming --impure
notify-send -u low -a NixOS -i "$HOME/.config/swaync/icons/nixos.png" "NixOS" '<span foreground="#aaffff"><b>Build done!</b></span>'


echo -e "\n\e[1m - - - - - - - - Commit - - - - - - - -\e[0m\n"

# git
gen=$(nixos-rebuild list-generations | grep True | awk '{ print $1, $2, $3, $4, $5 }')
git commit -am "$gen"
git push

echo -e "\n\e[1m - - - - - Generation Cleanup - - - - -\e[0m\n"

# clean up old nixos generations
sudo bash $HOME/.config/nixos/scripts/trim_generations.sh 25 30 system
# clean up old home-manager generations
home-manager expire-generations "-15 days"

popd
