{ config, pkgs, ... }:

{
  xdg.configFile."niri/config.kdl".text = ''
    spawn-at-startup "noctalia"
    spawn-at-startup "fcitx5" "-d"
    
    input {
      keyboard {
        xkb {
          layout "us" 
        }
      }

      touchpad {
        tap
        natural-scroll
      }
    }

    layout {
      gaps 12

      default-column-width {
        proportion 0.5
      }

      focus-ring {
        width 2
      }
    }

    window-rule {
      geometry-corner-radius 16
      clip-to-geometry true
    }

    window-rule {
      match app-id="dev.noctalia.Noctalia"
      open-floating true
    }

    window-rule {
      match app-id="^kitty$"
      draw-border-with-background false
    }

    binds {
      Mod+T {
        spawn "${pkgs.kitty}/bin/kitty";
      }

      Mod+E { spawn "${pkgs.coreutils}/bin/env" "LANG=zh_TW.UTF-8" "LC_MESSAGES=zh_TW.UTF-8" "LANGUAGE=zh_TW:en" "${pkgs.nemo-with-extensions}/bin/nemo" "--no-desktop"; }

      
      Mod+Left  { focus-column-left; }
      Mod+Right { focus-column-right; }
      Mod+Up    { focus-workspace-up; }
      Mod+Down  { focus-workspace-down; }

      // 最大化視窗欄
      Mod+F { maximize-column; }

      // 最大化視窗
      Mod+Ctrl+F { maximize-window-to-edges; }

      // 全螢幕
      Mod+Shift+F { fullscreen-window; }

      Mod+S repeat=false {
        spawn "noctalia" "msg" "panel-toggle" "launcher";
      }

      Mod+Q { close-window; }
    }

  include optional=true "${config.xdg.configHome}/niri/noctalia.kdl"
  '';
}
