{ ... }:

{
  hardware.bluetooth.enable = true;

  services.upower.enable = true;
  services.power-profiles-daemon.enable = true;

  # Credential storage
  services.gnome.gnome-keyring.enable = true;
}
