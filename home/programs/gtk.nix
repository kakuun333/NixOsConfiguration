{ pkgs, ... }:

{
  gtk = {
    enable = true;

    theme = {
      name = "adw-gtk3-dark";
      package = pkgs.adw-gtk3;
    };

    iconTheme = {
      name = "Papirus-Dark";
      package = pkgs.papirus-icon-theme;
    };

    font = {
      name = "Noto Sans";
      size = 11;
    };

    gtk3.extraCss = ''
      @import url("noctalia.css");
    '';

    gtk4.extraCss = ''
      @import url("noctalia.css");
    '';
  };

  home.packages = with pkgs; [
    nwg-look
  ];
}