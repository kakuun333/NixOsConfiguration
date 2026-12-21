{ config, lib, pkgs, ... }:

let
  credentialsFile = config.sops.secrets.noip-env.path;
in
{
  environment.systemPackages = [ pkgs.noip ];

  systemd.services.noip-duc = {
    description = "No-IP Dynamic Update Client";
    wantedBy = [ "multi-user.target" ];
    wants = [ "network-online.target" ];
    after = [ "network-online.target" ];
    unitConfig.ConditionFileNotEmpty = credentialsFile;

    # 使用這把 DDNS Key 所綁定的主機名稱。
    environment.NOIP_HOSTNAMES = "all.ddnskey.com";
    serviceConfig = {
      ExecStart = lib.getExe pkgs.noip;
      EnvironmentFile = credentialsFile;
      DynamicUser = true;
      Restart = "on-failure";
      RestartSec = "30s";
    };
  };
}
