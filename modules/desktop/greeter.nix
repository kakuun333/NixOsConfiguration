{ pkgs, inputs, config, lib, ... }:

{
  imports = [
    inputs.noctalia-greeter.nixosModules.default
  ];

  services.displayManager.noctalia-greeter = {
    enable = true;

    passwordless-sync-users = [ "kaku" ];

    settings = {
      session.default = "niri";
      user.default = "kaku";

      appearance = {
        # 同步 Noctalia 桌布配色
        scheme = "Synced";

        # 隱藏底部 Logo
        hide_logo = true;

        # 隱藏右上角配色選擇器
        scheme_selector_position = "hidden";

        # 電源按鈕位置
        power_buttons_position = "bottom-right";

        # 全域預設桌布效果
        wallpaper = {
          blur = 0.05;
          tint = 0.15;
        };

        # VMware 虛擬螢幕專屬桌布效果
        wallpapers."Virtual-1" = {
          blur = 0.05;
          tint = 0.15;
        };
      };

      clock = {
        enabled = true;
        position = "above-panel";
        time_format = "{:%H:%M}";
        date_format = "%Y年%m月%d日 %A";
        time_font_size = 56;
        date_font_size = 18;
      };

      keyboard.layout = "us";
      cursor.size = 24;
    };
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
}