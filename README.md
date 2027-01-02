# parrot-dotfiles

i3, zsh, Vim and my Fedora keybinds on Parrot OS 7. Works on laptops and in VMs.

## Install

As your normal user, not root:

```bash
sudo apt update && sudo apt install -y git
git clone https://github.com/Waresec2/parrotOS-dotfiles ~/parrot-dotfiles
~/parrot-dotfiles/install.sh
```

Log out and pick **i3** in the session menu on the login screen. KDE stays in
that menu as a fallback. Open Vim once so it can download its plugins.

The script is safe to run again. Configs it replaces are kept as `NAME.bak`.
If a step fails, it stops and says why. Fix that and run it again.

## Keys

| Keys | Does |
|---|---|
| Super+Enter | terminal (Alacritty) |
| Super+d | launcher (rofi) |
| Super+Shift+q | close window |
| Super+1 to 0 | go to workspace (add Shift to move the window there) |
| Super+h/j/k/l | focus left/down/up/right (add Shift to move the window) |
| Super+arrows | same as h/j/k/l. In a VM, Left/Right switch workspaces 1-4 instead |
| Super+f / w / e | fullscreen / tabs / split |
| Super+Space | switch focus between tiled and floating (add Shift to float a window) |
| Super+r | resize mode, Esc to leave |
| Super+Esc | lock |
| PrtSc | drag a box, screenshot goes to the clipboard |
| Super+Shift+d | refit the screen after plugging in a monitor or resizing a VM |
| Super+Shift+c / r / e | reload / restart / exit i3 |

## VMs

On the Fedora host, i3 catches Super shortcuts before the VM sees them. The
files in `fedora-host/` fix that: while a VM window is focused, Fedora keeps
only Super+number and PrtSc, and the VM gets the rest.

Set it up once in the Fedora dotfiles. Skip this if the i3 config there already
has a `mode "vm"` block.

```bash
sudo dnf install jq
git clone https://github.com/Waresec2/parrotOS-dotfiles ~/parrot-dotfiles
cp ~/parrot-dotfiles/fedora-host/* ~/dotfiles/i3/.config/i3/
echo 'include ~/.config/i3/vm-mode.conf' >> ~/dotfiles/i3/.config/i3/config
cd ~/dotfiles && stow -R i3
i3 -C && i3-msg restart
```

It also needs `export SPICE_NOGRAB=1` in Fedora's `.zprofile`.

## Layout

`home/` mirrors `~`. The installer links every file in it to the same place, so
adding a config means adding a file and running `install.sh` again. Packages
are listed at the top of `install.sh`.

`i3/config` loads `laptop.conf` on real hardware and `vm.conf` in a VM.

Vim comes from [vim_config](https://github.com/Waresec2/vim_config), cloned to
`~/.vim`.

## Settings for one machine

Change these if a machine needs it:

- **Text too small:** put `Xft.dpi: 120` in `~/.Xresources` and log in again.
- **Terminal font size:** put this in `~/.config/alacritty/local.toml`:
  ```toml
  [font]
  size = 13
  ```
- **Wallpaper:** the default is in `home/media/wallpapers/`. To use another, put it in
  `~/media/wallpapers/` and change the filename in `i3/config`.

## Update

```bash
cd ~/parrot-dotfiles && git pull && ./install.sh
```
