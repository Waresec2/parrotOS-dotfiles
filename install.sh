#!/bin/bash
#
# Set up i3, zsh, Vim and my keybinds on Parrot OS 7.
# Safe to run again. Configs it replaces are kept as NAME.bak.

set -euo pipefail

REPO=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
readonly REPO
readonly VIM_REPO=https://github.com/Waresec2/vim_config
readonly FONT_VERSION=v3.5.1
readonly FONT_SHA256=04d5e8f903693f9dd13e16f867e994834e681eb3c72c0d337a770dcda09010cf
readonly FONT_URL=https://github.com/ryanoasis/nerd-fonts/releases/download/$FONT_VERSION/JetBrainsMono.tar.xz
readonly FONT_DIR=$HOME/.local/share/fonts/JetBrainsMonoNerdFont

readonly PACKAGES=(
  # X and i3, plus what a bare i3 session lacks: admin password prompts
  # (lxpolkit), notifications (dunst) and a Wi-Fi menu (network-manager-applet)
  xserver-xorg x11-xserver-utils
  i3-wm i3lock xss-lock dex autotiling
  lxpolkit dunst network-manager-applet
  # Terminal, launcher, bar, wallpaper
  alacritty rofi polybar feh
  # Screenshots and volume
  maim xclip pavucontrol pulseaudio-utils wireplumber
  # Shell
  zsh zsh-autosuggestions zsh-syntax-highlighting starship
  # Vim with clipboard support, then what its plugins and this script call
  vim-gtk3 git curl xz-utils fontconfig
  # Fonts for i3, the bar and other apps
  fonts-inter fonts-jetbrains-mono
)
# Blur and Bluetooth, for real hardware only
readonly LAPTOP_PACKAGES=(picom blueman)
# jq reads the current workspace for the workspace keys in VMs
readonly VM_PACKAGES=(jq)
# Shared clipboard and automatic resizing under virt-manager
readonly KVM_PACKAGES=(spice-vdagent)

step() {
  printf '\n==> %s\n' "$*"
}

die() {
  printf 'ERROR: %s\n' "$*" >&2
  exit 1
}

# A config folder that is a link (GNU Stow makes them) would send new files
# into another repo, so stop before changing anything.
check_folders() {
  local folder
  while IFS= read -r -d '' folder; do
    if [[ -L $HOME/$folder ]]; then
      die "$HOME/$folder is a link to $(readlink -f "$HOME/$folder")." \
        "Remove the link (GNU Stow: stow -D PACKAGE), then run this again."
    fi
  done < <(cd "$REPO/home" && find . -mindepth 1 -type d -printf '%P\0')
}

# Free a path for a new link or folder. A real file or folder is kept as
# NAME.bak. A link holds no data, so it is just removed.
make_room() {
  if [[ -L $1 ]]; then
    rm "$1"
  elif [[ -e $1 ]]; then
    mv -T --backup=numbered "$1" "$1.bak"
    echo "kept your old $1 as $1.bak"
  fi
}

install_packages() {
  local packages=("${PACKAGES[@]}")
  case "$(systemd-detect-virt --vm)" in
    none) packages+=("${LAPTOP_PACKAGES[@]}") ;;
    kvm | qemu) packages+=("${VM_PACKAGES[@]}" "${KVM_PACKAGES[@]}") ;;
    *) packages+=("${VM_PACKAGES[@]}") ;;
  esac
  sudo apt-get update
  # --no-remove: stop rather than uninstall anything Parrot came with
  sudo apt-get install --yes --no-install-recommends --no-remove "${packages[@]}"
}

# Link every file under home/ to the same place in ~.
link_configs() {
  local file target link
  while IFS= read -r -d '' file; do
    target=$REPO/home/$file
    link=$HOME/$file
    if [[ $(readlink "$link") == "$target" ]]; then
      continue
    fi
    mkdir -p "$(dirname "$link")"
    make_room "$link"
    ln -s "$target" "$link"
    echo "linked $link"
  done < <(cd "$REPO/home" && find . -type f -printf '%P\0' | sort -z)
}

install_vim_config() {
# Parrot's own version of this file has errors that break ~/.vim
  echo 'runtime! debian.vim' | sudo tee /etc/vim/vimrc >/dev/null
  if [[ $(git -C ~/.vim remote get-url origin 2>/dev/null) == *Waresec2/vim_config* ]]; then
    git -C ~/.vim pull --ff-only ||
      die "couldn't update ~/.vim. Sort out the git error above, then run this again."
    return
  fi
  make_room ~/.vim
  # GIT_TERMINAL_PROMPT=0: fail instead of asking for a login if the repo is private
  GIT_TERMINAL_PROMPT=0 git clone "$VIM_REPO" ~/.vim ||
    die "couldn't clone $VIM_REPO. Make sure it is public, then run this again."
}

install_nerd_font() {
  local archive=$FONT_DIR/JetBrainsMono.tar.xz
  if [[ $(cat "$FONT_DIR/.version" 2>/dev/null) == "$FONT_VERSION" ]]; then
    echo "already installed"
    return
  fi
  mkdir -p "$FONT_DIR"
  curl -fsSL -o "$archive" "$FONT_URL"
  echo "$FONT_SHA256  $archive" | sha256sum --check --quiet ||
    die "the font download doesn't match its checksum. Run this again."
  tar -xJf "$archive" -C "$FONT_DIR"
  rm "$archive"
  echo "$FONT_VERSION" >"$FONT_DIR/.version"
  fc-cache -f
}

use_zsh() {
  local user
  user=$(id -un)
  if [[ $(getent passwd "$user" | cut -d: -f7) != */zsh ]]; then
    sudo chsh -s "$(command -v zsh)" "$user"
  fi
}

main() {
  if ((EUID == 0)); then
    die "run this as your normal user, not with sudo"
  fi
  if ! command -v apt-get >/dev/null; then
    die "this needs Parrot OS, or another Debian-based system"
  fi
  check_folders

  step "Installing packages"
  install_packages
  step "Linking configs"
  link_configs
  step "Installing Vim config"
  install_vim_config
  step "Installing Nerd Font"
  install_nerd_font
  step "Making zsh your shell"
  use_zsh
  step "Done. Log out, then pick i3 in the session menu on the login screen."
}

main "$@"
