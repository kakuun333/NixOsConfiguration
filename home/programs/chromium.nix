{ config, lib, pkgs, ... }:

{
  home.packages = [
    (pkgs.chromium.override {
      commandLineArgs = lib.escapeShellArg "--user-data-dir=${config.xdg.dataHome}/chromium-automation";
    })
  ];
}
