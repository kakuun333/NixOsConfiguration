{ config, inputs, ... }:

{
  imports = [
    inputs.noctalia.homeModules.default
  ];

  # 將 Git Repository 中的桌布部署至家目錄
  home.file."Pictures/Wallpapers/NixOS".source =
    ../../assets/wallpapers;

  programs.noctalia = {
    enable = true;

    settings = {
      bar.default.position = "bottom";

      shell = {
        lang = "zh_TW.UTF-8";
        time_format = "{:%H:%M}";
        date_format = "%Y年%m月%d日 %A";

        screenshot = {
          directory = "${config.home.homeDirectory}/Pictures/Screenshots";
          save_to_file = true;
        };

        greeter_sync = {
          auto_sync = true;
          privilege_command = "pkexec";
        };
      };

      # 主題
      theme = {
        mode = "dark";
        source = "wallpaper";
        wallpaper_scheme = "m3-content";

        # niri 配色
        templates = {
          enable_builtin_templates = true;
          builtin_ids = [
            "niri"
            "gtk3"
            "gtk4"
          ];
        };
      };

      wallpaper = {
        enabled = true;

        directory =
          "${config.home.homeDirectory}/Pictures/Wallpapers/NixOS";

        default.path =
          "${config.home.homeDirectory}/Pictures/Wallpapers/NixOS/default.png";

        fill_mode = "crop";

        transition = [ "fade" ];
        transition_duration = 1000;

        automation.enabled = false;
      };
    };
  };
}
