#!/bin/zsh
echo "Adding symlinks"

mkdir -p ~/.config

# Dotfiles
ln -nfs ~/dotfiles/shared/zshrc ~/.zshrc

ln -nfs ~/dotfiles/shared/starship.toml ~/.config/starship.toml

ln -nfs ~/dotfiles/shared/gitconfig ~/.gitconfig
mkdir -p ~/.config/git && ln -nfs ~/dotfiles/macos/platform.gitconfig ~/.config/git/platform.gitconfig

ln -nfs ~/dotfiles/macos/ideavimrc ~/.ideavimrc

ln -nfs ~/dotfiles/shared/tmux ~/.config/tmux

ln -nfs ~/dotfiles/shared/nvim ~/.config/nvim

ln -nfs ~/dotfiles/shared/wezterm ~/.config/wezterm

#ln -nfs ~/dotfiles/yabai ~/.config/yabai

ln -nfs ~/dotfiles/macos/skhd ~/.config/skhd

mkdir -p ~/.config/eza && ln -nfs ~/dotfiles/shared/eza-catppuccin-theme.yml ~/.config/eza/theme.yml

# initialize new settings
source ~/.zshrc
