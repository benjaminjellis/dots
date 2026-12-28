# Import alongside hardware-configuration.nix in the host's configuration.nix.
{ lib, pkgs, ... }:

{
  nixpkgs.hostPlatform = lib.mkDefault "aarch64-linux";
  time.timeZone = lib.mkDefault "Europe/London";
  networking.networkmanager.enable = true;
  hardware.bluetooth.enable = true;

  users.users.ben = {
    isNormalUser = true;
    extraGroups = [ "wheel" "networkmanager" ];
    shell = pkgs.fish;
  };

  programs.fish.enable = true;
  programs.hyprland.enable = true;
  security.pam.services.swaylock = {};
  security.polkit.enable = true;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    pulse.enable = true;
    alsa.enable = true;
    wireplumber.enable = true;
  };

  i18n.inputMethod = {
    enable = true;
    type = "fcitx5";
    fcitx5 = {
      waylandFrontend = true;
      addons = with pkgs; [ fcitx5-mozc fcitx5-gtk ];
    };
  };

  fonts.packages = with pkgs; [
    noto-fonts-cjk-sans
    noto-fonts-color-emoji
    nerd-fonts.jetbrains-mono
  ];

  # Let LazyVim use Nix-provided executables on this host.
  environment.sessionVariables.DOTS_NVIM_NIX = "1";

  environment.systemPackages = with pkgs; [
    # Desktop and commands invoked by hypr/lua and the Quickshell bar.
    ghostty yazi quickshell swaynotificationcenter swaylock
    hyprpaper hypridle hyprsunset hyprlauncher hyprpolkitagent
    hyprshot grim slurp wf-recorder wl-clipboard
    brightnessctl playerctl bluetui pulseaudio libnotify
    python3 jq lua psmisc

    # Shell and development tools.
    stow btop less ripgrep git jujutsu neovim
    gcc gnumake pkg-config rustup rust-analyzer

    # LazyVim plugin builds, language servers, formatting and debugging.
    curl unzip gnutar gzip fd tree-sitter nodejs gh lazygit
    lua-language-server stylua shfmt shellcheck
    pyright ruff yaml-language-server vscode-langservers-extracted gleam
    python3Packages.debugpy lldb

    # Keep the browser command used by the shared Arch keybindings.
    (writeShellScriptBin "helium-browser" ''
      exec ${chromium}/bin/chromium "$@"
    '')
  ];
}
