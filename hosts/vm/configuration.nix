{ config, pkgs, lib, ... }:

{
  imports = [
    ../../modules/common.nix
    ./hardware-configuration.nix
  ];

  networking.hostName = "kaku-vm";

  # Bootloader
  boot.loader.systemd-boot.enable = false;

  boot.loader.grub = {
    enable = true;
    devices = [ "nodev" ];
    efiSupport = true;
    efiInstallAsRemovable = true;
    configurationLimit = 10;
  };

  boot.loader.efi = {
    efiSysMountPoint = "/boot";
    canTouchEfiVariables = false;
  };

  # VMware rendering compatibility
  services.greetd.settings.default_session.command =
    lib.mkForce (
      "${pkgs.coreutils}/bin/env "
      + "LIBGL_ALWAYS_SOFTWARE=1 "
      + "WLR_RENDERER=pixman "
      + "XDG_DATA_DIRS=${config.services.displayManager.sessionData.desktops}/share "
      + "NOCTALIA_GREETER_LOG=/var/lib/noctalia-greeter/debug.log "
      + "WLR_LOG=debug "
      + "${config.services.displayManager.noctalia-greeter.package}/bin/noctalia-greeter-session"
    );

  services.displayManager.noctalia-greeter.settings = {
    appearance.wallpapers."Virtual-1" = {
      blur = 0.05;
      tint = 0.15;
    };
  };

  system.stateVersion = "26.11";
}