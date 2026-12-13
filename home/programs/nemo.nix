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

  xdg.desktopEntries.nemo = {
    name = "檔案總管";
    genericName = "檔案管理員";
    icon = "system-file-manager";

    exec = "${pkgs.coreutils}/bin/env LANG=zh_TW.UTF-8 LC_MESSAGES=zh_TW.UTF-8 LANGUAGE=zh_TW:en ${pkgs.nemo-with-extensions}/bin/nemo --no-desktop %U";

    terminal = false;
    categories = [ "System" "FileManager" ];
    mimeType = [
      "inode/directory"
      "application/x-gnome-saved-search"
    ];
  };

  # 使用 Kitty 作為預設終端機
  dconf.settings = {
    "org/cinnamon/desktop/applications/terminal" = {
      exec = "${pkgs.kitty}/bin/kitty";
    };
  };
}