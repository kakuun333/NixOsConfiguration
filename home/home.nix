{ config, pkgs, ... }:

{
  imports = [
    ./programs/niri.nix
    ./programs/noctalia.nix
    ./programs/chromium.nix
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
    vivaldi
    google-chrome

    # AI App
    chatgpt

    # python
    python3
    uv

    # discord
    discord

    # 工作管理員
    mission-center

    # 磁碟管理員
    gnome-disk-utility
  ];
  
  home.sessionVariables = {
    EDITOR = "vim";
    BROWSER = "vivaldi";
  };

  xdg.mimeApps.defaultApplications = {
    "text/html" = [ "vivaldi-stable.desktop" ];
    "application/xhtml+xml" = [ "vivaldi-stable.desktop" ];
    "x-scheme-handler/http" = [ "vivaldi-stable.desktop" ];
    "x-scheme-handler/https" = [ "vivaldi-stable.desktop" ];
  };
}

