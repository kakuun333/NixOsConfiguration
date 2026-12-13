{ pkgs, lib, ... }:

{
  imports = [
    ../../modules/common.nix
    ../../modules/docker.nix
    ./hardware-configuration.nix
  ];

  networking.hostName = "kaku-laptop";

  # Battery management
  services.upower.enable = true;
  services.power-profiles-daemon.enable = true;

  # Bluetooth
  hardware.bluetooth.enable = true;

  # Bootloader settings:
  boot.loader.efi.efiSysMountPoint = lib.mkForce "/boot/efi";

  system.stateVersion = "26.11";
}
