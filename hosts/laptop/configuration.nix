{ pkgs, lib, ... }:

let
  rustdesk = pkgs.callPackage ../../packages/rustdesk.nix { };
  rustdeskPython = pkgs.python3.withPackages (ps: [ ps.tomlkit ]);
in
{
  imports = [
    ../../modules/common.nix
    ../../modules/docker.nix
    ../../modules/no-ip.nix
    ../../modules/korean-presentation-practice.nix
    ./secrets.nix
    ./hardware-configuration.nix
  ];

  networking.hostName = "kaku-laptop";

  # GTX 1650 Ti 負責渲染，Intel 內顯負責內建螢幕輸出。
  services.xserver.videoDrivers = [ "modesetting" "nvidia" ];
  hardware.nvidia = {
    open = true;
    modesetting.enable = true;
    prime = {
      intelBusId = "PCI:0:2:0";
      nvidiaBusId = "PCI:1:0:0";
      offload.enable = true;
    };
  };
  environment.sessionVariables = {
    __NV_PRIME_RENDER_OFFLOAD = "1";
    __GLX_VENDOR_LIBRARY_NAME = "nvidia";
    __VK_LAYER_NV_optimus = "NVIDIA_only";
  };
  home-manager.users.kaku.xdg.configFile."niri/config.kdl".text = lib.mkAfter ''
    debug {
      render-drm-device "/dev/dri/by-path/pci-0000:01:00.0-render"
    }
  '';

  environment.systemPackages = [ rustdesk ];
  boot.kernelModules = [ "uinput" ];

  # 在 Wayland 工作階段提供 RustDesk 遠端鍵盤與滑鼠輸入。
  systemd.services.rustdesk = {
    description = "RustDesk remote desktop service";
    wantedBy = [ "multi-user.target" ];
    after = [ "network.target" "systemd-user-sessions.service" ];
    path = with pkgs; [ sudo procps gawk which ];
    # 首次啟動時，登入畫面的 --server 尚未同步使用者設定。
    environment.RUSTDESK_DRM_CAPTURE = "Y";
    preStart = ''
      ${rustdeskPython}/bin/python3 - <<'PY'
      from pathlib import Path
      from tempfile import NamedTemporaryFile
      import tomlkit

      # RustDesk 會同步 root 與工作階段的設定，並持續寫入此檔案。
      path = Path.home() / ".config/rustdesk/RustDesk2.toml"
      path.parent.mkdir(mode=0o700, parents=True, exist_ok=True)
      original = path.read_text() if path.exists() else ""
      config = tomlkit.parse(original)
      options = config.setdefault("options", tomlkit.table())
      options.update({
          "allow-drm-capture": "Y",
          "approve-mode": "password",
          "verification-method": "use-permanent-password",
      })
      updated = tomlkit.dumps(config)
      if updated != original:
          with NamedTemporaryFile(mode="w", dir=path.parent, delete=False) as tmp:
              tmp.write(updated)
          Path(tmp.name).replace(path)
      PY
    '';
    serviceConfig = {
      ExecStart = "${lib.getExe rustdesk} --service";
      Restart = "on-failure";
      RestartSec = "5s";
      # 官方執行檔以 root 執行時只接受這個固定的 libdrmtap 路徑。
      BindReadOnlyPaths = [ "${rustdesk}/lib/rustdesk:/usr/lib/rustdesk" ];
    };
  };

  # noctalia-greeter blur effect
  services.displayManager.noctalia-greeter.settings = {
    appearance.wallpapers."eDP-1" = {
      blur = 0.3;
      tint = 0.3;
    };
  };

  # Battery management
  services.upower.enable = true;
  services.power-profiles-daemon.enable = true;

  # Bluetooth
  hardware.bluetooth.enable = true;

  # Bootloader settings:
  boot.loader.efi.efiSysMountPoint = lib.mkForce "/boot/efi";

  system.stateVersion = "26.11";
}
