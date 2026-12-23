## Setup

Run `./setup.sh` 

Setup checks installed packages, prefers configured Pacman repositories and
uses Paru for missing packages outside those repositories. It builds Paru
when needed. Review AUR builds for your architecture. 
GNU Stow links the configs into `~/.config`. Resolve any
conflicting files reported by Stow and rerun the script.

## Japanese input

This repo starts `fcitx5 -d` from Hyprland and sets the Fcitx environment
variables in `hypr/lua/settings.lua`. After installing, restart Hyprland, run
`fcitx5-configtool`, add Mozc, then switch input methods with `Ctrl+Space`.

`fcitx5/conf/waylandim.conf` keeps the Wayland virtual keyboard alive across
input-method activation changes. This is a reversible mitigation for keyboard
resets, not a confirmed fix for interrupted Mozc composition. Fcitx must be
restarted after changing it. To undo it, set `PersistentVirtualKeyboard=False`
and restart Fcitx.

