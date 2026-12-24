{ config, ... }:

{
  programs.uv = {
    enable = true;
    python.versions = [ "3.14" ];
    python.default = "3.14";
  };

  home.sessionPath = [ "${config.home.homeDirectory}/.local/bin" ];
}
