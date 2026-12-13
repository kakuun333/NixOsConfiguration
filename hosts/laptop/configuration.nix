{ pkgs, ... }:

{
  imports = [
    ../../modules/common.nix
    ./hardware-configuration.nix
  ];

  networking.hostName = "kaku-laptop";

  # Battery management
  services.upower.enable = true;
  services.power-profiles-daemon.enable = true;

  # Bluetooth
  hardware.bluetooth.enable = true;

  # Bootloader settings:
  # 依照筆記型電腦的實際安裝環境設定

  system.stateVersion = "26.11";
}