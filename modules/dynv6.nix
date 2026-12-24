{ config, lib, pkgs, ... }:

let
  cfg = config.services.dynv6-ipv4;
  connection = config.networking.networkmanager.ensureProfiles.profiles.${cfg.connectionProfile}.connection;
in
{
  options.services.dynv6-ipv4 = {
    enable = lib.mkEnableOption "透過 dynv6 自動更新公網 IPv4";
    connectionProfile = lib.mkOption {
      type = lib.types.str;
      example = "home-ethernet";
      description = "允許更新 IPv4 的 NetworkManager ensureProfiles 設定檔名稱。";
    };
    environmentFile = lib.mkOption {
      type = lib.types.str;
      example = "/run/secrets/dynv6-env";
      description = "含有 DYNV6_ZONE 與 DYNV6_TOKEN 的 systemd EnvironmentFile 絕對路徑。";
    };
    interval = lib.mkOption {
      type = lib.types.str;
      default = "30min";
      description = "兩次 IPv4 更新之間的 systemd 時間間隔。";
    };
  };

  config = lib.mkIf cfg.enable {
    systemd.services.dynv6-ipv4 = {
      description = "更新 dynv6 網域的公網 IPv4";
      after = [ "network-online.target" ];
      wants = [ "network-online.target" ];
      unitConfig.ConditionFileNotEmpty = cfg.environmentFile;
      serviceConfig = {
        Type = "oneshot";
        EnvironmentFile = cfg.environmentFile;
        DynamicUser = true;
        LimitCORE = 0;
        TimeoutStartSec = "45s";
      };
      script = ''
        set -eu -o pipefail
        interface=${lib.escapeShellArg connection.interface-name}
        expected=${lib.escapeShellArg "${connection.id}:${connection.uuid}:${connection.interface-name}:activated"}
        active=$(LC_ALL=C ${pkgs.networkmanager}/bin/nmcli -t -f NAME,UUID,DEVICE,STATE connection show --active)
        if ! grep -Fxq -- "$expected" <<< "$active"; then
          echo "指定的 NetworkManager 連線尚未啟用，略過 dynv6 IPv4 更新。"
          exit 0
        fi

        : "''${DYNV6_ZONE:?缺少 DYNV6_ZONE}" "''${DYNV6_TOKEN:?缺少 DYNV6_TOKEN}"
        # curl 從 stdin 讀取 token，避免讓 token 出現在程序參數。
        reply=$(printf '%s' "$DYNV6_TOKEN" | ${lib.getExe pkgs.curl} \
          --ipv4 --interface "if!$interface" --noproxy '*' \
          --silent --show-error --fail --max-time 30 --get \
          --data-urlencode "zone=$DYNV6_ZONE" --data-urlencode "token@-" \
          --data-urlencode "ipv4=auto" https://ipv4.dynv6.com/api/update)
        case "$reply" in
          "addresses updated"|"addresses unchanged") printf '%s\n' "$reply" ;;
          *) echo "dynv6 未確認更新，請檢查 zone 與 HTTP token。" >&2; exit 1 ;;
        esac
      '';
    };

    systemd.timers.dynv6-ipv4 = {
      description = "定期同步 dynv6 IPv4";
      wantedBy = [ "timers.target" ];
      timerConfig = {
        OnBootSec = "1min";
        OnUnitActiveSec = cfg.interval;
        AccuracySec = "15s";
      };
    };
  };
}
