{ lib, ... }:

{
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
}
