To create symlinks using stow (`sudo pacman -S stow`) run:

```
stow . -t ~/.config
```

To install some basic deps (linux only)

```
sudo pacman -S --needed - < packages.txt
```

then install paru (linux only)

```
sudo pacman -S --needed base-devel
git clone https://aur.archlinux.org/paru.git
cd paru
makepkg -si
```

Once paru is installed then install some basic paru deps (linux only)

```
paru -S --needed - < paru-packages.txt
```

Japanese romaji input on Arch + Hyprland uses Fcitx5 with Mozc:

```
sudo pacman -S --needed fcitx5 fcitx5-configtool fcitx5-gtk fcitx5-mozc fcitx5-qt
```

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

## widevine for helium

For a fresh setup, allow Helium to install Widevine once, quit it fully,
then run these commands once in Bash.

```bash
(
  set -e
  cd ~/.config/net.imput.helium
  test -s /opt/WidevineCdm/chromium/_platform_specific/linux_arm64/libwidevinecdm.so
  test ! -e WidevineCdm.before-system
  mkdir -m 700 WidevineCdm.system
  hint=WidevineCdm.system/latest-component-updated-widevine-cdm
  printf '%s' '{"Path":"/opt/WidevineCdm/chromium"}' > "$hint"
  chmod 400 "$hint"
  chmod 500 WidevineCdm.system
  mv -T WidevineCdm WidevineCdm.before-system
  mv -T WidevineCdm.system WidevineCdm || mv -T WidevineCdm.before-system WidevineCdm
)
```

To restore Helium's original copy, quit Helium and run

```bash
cd ~/.config/net.imput.helium &&
  test -d WidevineCdm.before-system &&
  mv -T WidevineCdm WidevineCdm.system &&
  mv -T WidevineCdm.before-system WidevineCdm
```
