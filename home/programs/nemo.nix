{ lib, pkgs, ... }:

{
  home.packages = with pkgs; [
    nemo-with-extensions
  ];

  xdg.dataFile."thumbnailers/gdk-pixbuf-thumbnailer.thumbnailer".source =
    "${pkgs.gdk-pixbuf}/share/thumbnailers/gdk-pixbuf-thumbnailer.thumbnailer";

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

  dconf.settings = {
    "org/nemo/preferences" = {
      default-folder-viewer = "list-view";

      # 64MiB 以內大小的圖片檔會產生縮圖
      thumbnail-limit = lib.hm.gvariant.mkUint64 (64 * 1024 * 1024);
    };

    # 使用 Kitty 作為預設終端機
    "org/cinnamon/desktop/applications/terminal" = {
      exec = "${pkgs.kitty}/bin/kitty";
    };
  };
}
