{ config, inputs, lib, pkgs, ... }:

let
  secretsFile = ../../secrets/laptop.json;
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
      noip-env = {
        restartUnits = [ "noip-duc.service" ];
      };
    };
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
