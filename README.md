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
| Super+arrows | same as h/j/k/l |
| Super+f / w / e | fullscreen / tabs / split |
| Super+Space | switch focus between tiled and floating (add Shift to float a window) |
| Super+r | resize mode, Esc to leave |
| Super+Esc | lock |
| PrtSc | drag a box, screenshot goes to the clipboard |
| Super+Shift+d | refit the screen after plugging in a monitor or resizing a VM |
| Super+Shift+c / r / e | reload / restart / exit i3 |

## VMs

In virt-manager the VM takes the keyboard while its window has focus and the
pointer is over it, so every shortcut, Super+number included, works in the VM.

- **Ctrl+Alt** (press and let go) hands the keyboard back to Fedora. Press your
  Fedora shortcut next, before you move the mouse: moving it over the VM takes
  the keyboard again. Moving the pointer off the VM's window also hands it back.
- For fullscreen, give the VM its own Fedora workspace and use Fedora's
  Super+f. Leave it with Ctrl+Alt, then Super+f. Skip virt-manager's own
  fullscreen.

On the Fedora host, `SPICE_NOGRAB` must not be set, or the VM never takes the
keyboard.

## Layout

`home/` mirrors `~`. The installer links every file in it to the same place, so
adding a config means adding a file and running `install.sh` again. Packages
are listed at the top of `install.sh`.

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
