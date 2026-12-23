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

## NixOS on ARM64

For a fresh NixOS install, copy `dots.nix` beside the generated
`configuration.nix` and add `./dots.nix` to its existing `imports` list.
Keep the generated hardware, boot and state version settings. Use a nixpkgs
revision with Lua-enabled Hyprland and hyprlauncher.

The module assumes a user named `ben`. Set its password with `passwd ben`
as root after installation. Log in as that user on a console and run these
commands from the repo instead of running the Arch setup script.

```sh
mkdir -p "$HOME/.config"
stow --dir "$PWD" --target "$HOME/.config" .
rustup default stable
start-hyprland
```

The browser shortcuts launch Chromium through a `helium-browser` wrapper.
Helium themes and Helium-specific window matching don't carry over.

### LazyVim on NixOS

After rebuilding, log out and back in so Neovim inherits `DOTS_NVIM_NIX=1`.
Start `nvim` normally. lazy.nvim still downloads plugins and Tree-sitter
builds parsers locally. The module supplies development tools on PATH and
disables Mason for this configuration. Add new language tools to
`dots.nix` or a project development shell.

Run `:checkhealth vim.lsp` with a project file open to check attached servers.
Python debugging uses `debugpy-adapter` and Rust uses `lldb-dap`.
OCaml and Racket tooling still need their own project environments.
