{ lib, pkgs, ... }:

let
  name = "korean-presentation-practice";
  projectDir = "/home/kaku/Projects/${name}";
  serviceDir = "/srv/${name}";
  port = 8765;

  server = pkgs.writeShellScriptBin name ''
    set -eu
    cd -- "''${KOREAN_PRESENTATION_PRACTICE_PROJECT_DIR:-${projectDir}}"
    export LD_LIBRARY_PATH="/run/opengl-driver/lib:${lib.makeLibraryPath [ pkgs.stdenv.cc.cc.lib pkgs.zlib ]}''${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
    export TTS_DEVICE=cuda
    export TTS_HOST="''${TTS_HOST:-0.0.0.0}" TTS_PORT="''${TTS_PORT:-${toString port}}" PYTHONUNBUFFERED=1
    exec .venv/bin/python -B server.py
  '';
in
{
  environment.systemPackages = [ server ];

  systemd.services.${name} = {
    description = "韓文報告練習與韓文語音服務";
    wantedBy = [ "multi-user.target" ];
    after = [ "network-online.target" ];
    wants = [ "network-online.target" ];
    environment = {
      KOREAN_PRESENTATION_PRACTICE_PROJECT_DIR = serviceDir;
      TTS_STATE_DIR = "/var/lib/${name}";
      TTS_MODEL_DIR = "/var/lib/${name}/models";
      TTS_CPU_THREADS = "2";
      TTS_SNAP_FRONTEND = "offline";
      HF_HOME = "/var/cache/${name}/hf";
      HOME = "/var/lib/${name}";
    };
    serviceConfig = {
      ExecStart = "${server}/bin/${name}";
      DynamicUser = true;
      # 服務唯讀掛載專案與 .venv，模型和音訊另存於服務目錄。
      ProtectHome = "tmpfs";
      BindReadOnlyPaths = [ "${projectDir}:${serviceDir}" ];
      ProtectSystem = "strict";
      SupplementaryGroups = [ "video" "render" ];
      PrivateTmp = true;
      NoNewPrivileges = true;
      RestrictSUIDSGID = true;
      LockPersonality = true;
      # systemd 將原有模型與快取目錄映射到新名稱。
      StateDirectory = "hanil-study:${name}";
      CacheDirectory = "hanil-study:${name}";
      StateDirectoryMode = "0700";
      CacheDirectoryMode = "0700";
      UMask = "0077";
      Restart = "on-failure";
      RestartSec = "5s";
    };
  };

  networking.firewall.allowedTCPPorts = [ port ];
}
