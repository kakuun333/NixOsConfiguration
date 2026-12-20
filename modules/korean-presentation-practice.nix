{ lib, pkgs, ... }:

let
  projectDir = "/home/kaku/Projects/hanil_nixos";
  serviceDir = "/srv/hanil-study";
  port = 8765;

  server = pkgs.writeShellScriptBin "hanil-server" ''
    set -eu
    cd -- "''${HANIL_PROJECT_DIR:-${projectDir}}"
    export LD_LIBRARY_PATH="/run/opengl-driver/lib:${lib.makeLibraryPath [ pkgs.stdenv.cc.cc.lib pkgs.zlib ]}''${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
    export TTS_DEVICE=cuda
    export TTS_HOST="''${TTS_HOST:-0.0.0.0}" TTS_PORT="''${TTS_PORT:-${toString port}}" PYTHONUNBUFFERED=1
    exec .venv/bin/python -B server.py
  '';
in
{
  environment.systemPackages = [ server ];

  systemd.services.hanil-study = {
    description = "韓日語感室與韓文語音服務";
    wantedBy = [ "multi-user.target" ];
    after = [ "network-online.target" ];
    wants = [ "network-online.target" ];
    environment = {
      HANIL_PROJECT_DIR = serviceDir;
      TTS_STATE_DIR = "/var/lib/hanil-study";
      TTS_MODEL_DIR = "/var/lib/hanil-study/models";
      TTS_CPU_THREADS = "2";
      TTS_SNAP_FRONTEND = "offline";
      HF_HOME = "/var/cache/hanil-study/hf";
      HOME = "/var/lib/hanil-study";
    };
    serviceConfig = {
      ExecStart = "${server}/bin/hanil-server";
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
      StateDirectory = "hanil-study";
      CacheDirectory = "hanil-study";
      StateDirectoryMode = "0700";
      CacheDirectoryMode = "0700";
      UMask = "0077";
      Restart = "on-failure";
      RestartSec = "5s";
    };
  };

  networking.firewall.allowedTCPPorts = [ port ];
}
