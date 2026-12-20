{ lib, pkgs, ... }:

{
  # 7-Zip 命令列工具與 Qt 圖形介面
  home.packages = [ pkgs._7zz (pkgs.callPackage ../../packages/7zip-qt.nix { }) ];

  xdg.mimeApps.defaultApplications = lib.genAttrs [
    "application/x-7z-compressed"
    "application/zip"
    "application/vnd.rar"
    "application/x-tar"
    "application/gzip"
    "application/x-bzip2"
    "application/x-xz"
    "application/zstd"
    "application/x-compressed-tar"
    "application/x-bzip2-compressed-tar"
    "application/x-xz-compressed-tar"
    "application/x-zstd-compressed-tar"
  ] (_: [ "7zip-qt.desktop" ]);
}
