{ autoscrollFlag, pkgs, ... }:

{
  home.packages = [
    (pkgs.vivaldi.override {
      commandLineArgs = autoscrollFlag;
    })
  ];

  home.sessionVariables.BROWSER = "vivaldi";

  xdg.mimeApps.defaultApplications = {
    "text/html" = [ "vivaldi-stable.desktop" ];
    "application/xhtml+xml" = [ "vivaldi-stable.desktop" ];
    "x-scheme-handler/http" = [ "vivaldi-stable.desktop" ];
    "x-scheme-handler/https" = [ "vivaldi-stable.desktop" ];
  };
}
