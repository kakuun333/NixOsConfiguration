{ config, inputs, pkgs, ... }:

{
  programs.npm = {
    enable = true;
    package = pkgs.nodejs_24;

    settings = {
      prefix = "${config.home.homeDirectory}/.npm-global";
    };
  };

  home.sessionPath = [
    "${config.home.homeDirectory}/.npm-global/bin"
  ];

  home.packages = [
    inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.codex
  ];
}
