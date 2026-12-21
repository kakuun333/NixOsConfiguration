{ lib, ... }:

{
  imports = [
    ../../modules/common.nix
    ../../modules/docker.nix
    ../../modules/no-ip.nix
    ../../modules/korean-presentation-practice.nix
    ./secrets.nix
    ./network.nix
    ./firewall.nix
    ./nvidia.nix
    ./rustdesk.nix
    ./noctalia-greeter.nix
    ./hardware-configuration.nix
  ];

  # Battery management
  services.upower.enable = true;
  services.power-profiles-daemon.enable = true;

  # Bluetooth
  hardware.bluetooth.enable = true;

  # Bootloader settings:
  boot.loader.efi.efiSysMountPoint = lib.mkForce "/boot/efi";

  system.stateVersion = "26.11";
}
