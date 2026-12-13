{ config, pkgs, ... }:

{
  imports = [
    ./programs/niri.nix
    ./programs/noctalia.nix
    ./programs/kitty.nix
    ./programs/vscodium.nix
    ./programs/gh.nix
    ./programs/npm.nix
    ./programs/starship.nix
    ./programs/nemo.nix
    ./programs/gtk.nix
    ./programs/bash.nix
    ./programs/powershell.nix
    ./programs/fastfetch.nix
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
    firefox
    vivaldi

    # GitHub
    github-desktop

    # AI App
    chatgpt

    # python
    python3
    uv

    # discord
    discord
  ];
  
  home.sessionVariables = {
    EDITOR = "vim";
    BROWSER = "firefox";
  };

  xdg.mimeApps.defaultApplications = {
    "text/html" = [ "firefox.desktop" ];
    "application/xhtml+xml" = [ "firefox.desktop" ];
    "x-scheme-handler/http" = [ "firefox.desktop" ];
    "x-scheme-handler/https" = [ "firefox.desktop" ];
  };
}

