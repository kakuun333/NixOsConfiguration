{ pkgs, ... }:

{
  imports = [
    ../../modules/common.nix
    ./hardware-configuration.nix
  ];

  networking.hostName = "kaku-desktop";

  # GPU driver settings:
  # 依照實際顯示卡設定

  # Bootloader settings:
  # 依照桌上型電腦的實際安裝環境設定

  system.stateVersion = "26.11";
}