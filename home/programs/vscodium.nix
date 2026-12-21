{ autoscrollFlag, pkgs, ... }:

{
  programs.vscodium = {
    enable = true;

    package = (pkgs.vscodium.override { commandLineArgs = autoscrollFlag; }).fhs;

    profiles.default.userSettings = {
      "editor.scrollOnMiddleClick" = true;
      "editor.selectionClipboard" = false;
    };

    mutableExtensionsDir = true;
  };
}
