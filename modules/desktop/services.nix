{ ... }:

{
  hardware.bluetooth.enable = true;

  services.upower.enable = true;
  services.power-profiles-daemon.enable = true;

  # Credential storage
  services.gnome.gnome-keyring.enable = true;


  services.gvfs.enable = true; # 網路磁碟、垃圾桶、遠端檔案存取
  services.udisks2.enable = true; # USB 隨身碟及磁碟掛載
  services.tumbler.enable = true; #	縮圖產生服務
  programs.dconf.enable = true; # 儲存 Nemo 的偏好設定
}
