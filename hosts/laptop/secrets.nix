{ config, inputs, lib, pkgs, ... }:

let
  secretsFile = ../../secrets/laptop.json;
  hasDynv6 = (builtins.fromJSON (builtins.readFile secretsFile)) ? dynv6-env;
  rustdesk = pkgs.callPackage ../../packages/rustdesk.nix { };
in
{
  imports = [ inputs.sops-nix.nixosModules.sops ];

  environment.systemPackages = [ pkgs.age pkgs.sops ];
  sops = {
    defaultSopsFile = secretsFile;
    defaultSopsFormat = "json";
    age.keyFile = "/var/lib/sops-nix/key.txt";
    age.sshKeyPaths = [ ];
    gnupg.sshKeyPaths = [ ];
    secrets = {
      rustdesk-password = {
        restartUnits = [ "rustdesk-password.service" ];
      };
    } // lib.optionalAttrs hasDynv6 {
      dynv6-env.restartUnits = [ "dynv6-ipv4.service" ];
    };
  };

  services.dynv6-ipv4 = lib.mkIf hasDynv6 {
    enable = true;
    connectionProfile = "home-ethernet";
    environmentFile = config.sops.secrets.dynv6-env.path;
  };

  systemd.services.rustdesk-password = {
    description = "套用 RustDesk 固定密碼";
    wantedBy = [ "multi-user.target" "rustdesk.service" ];
    after = [ "rustdesk.service" ];
    partOf = [ "rustdesk.service" ];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
      LoadCredential = "password:${config.sops.secrets.rustdesk-password.path}";
      Restart = "on-failure";
      RestartSec = "10s";
      LimitCORE = 0;
    };
    path = [ pkgs.procps ];
    script = ''
      password=$(cat "$CREDENTIALS_DIRECTORY/password")
      if [[ -z "$password" ]]; then
        echo "RustDesk 固定密碼為空。" >&2
        exit 1
      fi
      # CLI 在 IPC 尚未就緒時也可能回傳 0；確認 daemon 已接受變更。
      result=$(${lib.getExe rustdesk} --password "$password" 2>/dev/null)
      [[ "$result" == *"Done!" ]]
    '';
  };
}
