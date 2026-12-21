{ config, pkgs, ... }:

{
  imports = [
    ./programs/niri.nix
    ./programs/noctalia.nix
    ./programs/chromium.nix
    ./programs/vivaldi.nix
    ./programs/web-autoscroll.nix
    ./programs/kitty.nix
    ./programs/vscodium.nix
    ./programs/gh.nix
    ./programs/github-desktop.nix
    ./programs/npm.nix
    ./programs/starship.nix
    ./programs/nemo.nix
    ./programs/7zip.nix
    ./programs/gtk.nix
    ./programs/bash.nix
    ./programs/powershell.nix
    ./programs/fastfetch.nix
    ./programs/office365_flake.nix
    ./programs/neovim.nix
  ];


  home.username = "kaku";
  home.homeDirectory = "/home/kaku";

  home.stateVersion = "26.11";

  home.packages = with pkgs; [
    ripgrep
    fd
    eza
    jq

    wl-clipboard
    libnotify

    # 瀏覽器
    google-chrome

    # python
    python3
    uv

    # 工作管理員
    mission-center

    # 磁碟管理員
    gnome-disk-utility
  ];
  
  home.sessionVariables = {
    EDITOR = "vim";
  };
}

