{ pkgs, ... }:

{
  virtualisation.docker = {
    enable = true;
    enableOnBoot = true;

    autoPrune = {
      enable = true;
      dates = "weekly";
    };
  };

  users.users.kaku.extraGroups = [
    "docker"
  ];

  environment.systemPackages = with pkgs; [
    docker-compose
  ];
}   