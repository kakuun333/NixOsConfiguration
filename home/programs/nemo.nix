{ pkgs, ... }:

{
  home.packages = with pkgs; [
    nemo-with-extensions
  ];

  xdg.mimeApps = {
    enable = true;

    defaultApplications = {
      "inode/directory" = [ "nemo.desktop" ];
      "application/x-gnome-saved-search" = [ "nemo.desktop" ];
    };
  };

  # 使用 Kitty 作為預設終端機
  dconf.settings = {
    "org/cinnamon/desktop/applications/terminal" = {
      exec = "${pkgs.kitty}/bin/kitty";
    };
  };
}