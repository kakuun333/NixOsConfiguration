{ pkgs, lib, ... }:

{
  imports = [
    ../../modules/common.nix
    ../../modules/docker.nix
    ./hardware-configuration.nix
  ];

  networking.hostName = "kaku-laptop";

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
