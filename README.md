## Setup

Run `./setup.sh` as your normal user on x86_64 Arch or Arch Linux ARM
(aarch64). Close Helium, including web apps, for the first run. No arguments
or Omarchy installation are required.

Setup checks installed packages, prefers configured Pacman repositories and
uses Paru for missing packages outside those repositories. It builds Paru
when needed. Review AUR builds for your architecture. Rust Analyzer comes
from rustup. GNU Stow links the configs into `~/.config`. Resolve any
conflicting files reported by Stow and rerun the script.

- Super+B opens Personal. Super+Shift+B opens Work with an orange toolbar.
  New profiles start with collapsed vertical tabs. The orange left edge
  comes from `theme_toolbar`, which Helium also draws on the active tab.
  Rerun setup after editing the theme files and restart Helium to refresh.
  A managed `BrowserThemeColor` can prevent custom themes.
- The file manager is Yazi. Super+O opens bluetui in Ghostty and falls back
  to Blueman when bluetui is unavailable.

## Touch ID on thopter

The current Aurora host uses the Apple SEP driver, libfprint-git, fprintd
and aurora-touchid-rearm. Check `fprintd-list "$USER"` and
`systemctl is-active aurora-touchid-rearm.socket` after migration.
The current swaylock, sudo and polkit PAM files reference Omarchy’s lid
helper. Do not copy them verbatim onto plain Arch. Setup leaves PAM,
driver activation and fingerprint enrollment to the host.

## Japanese input

This repo starts `fcitx5 -d` from Hyprland and sets the Fcitx environment
variables in `hypr/lua/settings.lua`. After installing, restart Hyprland, run
`fcitx5-configtool`, add Mozc, then switch input methods with `Ctrl+Space`.

`fcitx5/conf/waylandim.conf` keeps the Wayland virtual keyboard alive across
input-method activation changes. This is a reversible mitigation for keyboard
resets, not a confirmed fix for interrupted Mozc composition. Fcitx must be
restarted after changing it. To undo it, set `PersistentVirtualKeyboard=False`
and restart Fcitx.

Personal Mozc dictionary entries live in `mozc/user-dictionary.tsv`. Import
that file from Mozc's dictionary tool:

```
/usr/lib/mozc/mozc_tool --mode=dictionary_tool
```

After importing, typing `ben`/`benn` in Mozc can convert directly to `ベン`.
