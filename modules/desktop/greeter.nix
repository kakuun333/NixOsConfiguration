{ pkgs, inputs, config, lib, ... }:

{
  imports = [
    inputs.noctalia-greeter.nixosModules.default
  ];

  services.displayManager.noctalia-greeter = {
    enable = true;

    settings = {
      session.default = "niri";
      user.default = "kaku";

      appearance.scheme = "Catppuccin";
      
      keyboard.layout = "us";
      cursor.size = 24;
    };
  };

  # Debug logging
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
}
