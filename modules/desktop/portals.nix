{ pkgs, ... }:

{
  xdg.portal = {
    enable = true;
    config.niri."org.freedesktop.impl.portal.FileChooser" = [ "gtk" ];

    extraPortals = with pkgs; [
      xdg-desktop-portal-gtk
    ];
  };
}
