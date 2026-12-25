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
      // 筆電音量與螢幕亮度鍵
      XF86AudioRaiseVolume  { spawn "noctalia" "msg" "volume-up"; }
      XF86AudioLowerVolume  { spawn "noctalia" "msg" "volume-down"; }
      XF86AudioMute repeat=false { spawn "noctalia" "msg" "volume-mute"; }
      XF86MonBrightnessUp   { spawn "noctalia" "msg" "brightness-up"; }
      XF86MonBrightnessDown { spawn "noctalia" "msg" "brightness-down"; }

      Mod+Shift+Slash { show-hotkey-overlay; }
      Mod+O repeat=false { toggle-overview; }

      Mod+T {
        spawn "${pkgs.kitty}/bin/kitty";
      }

      Mod+E { spawn "${pkgs.coreutils}/bin/env" "LANG=zh_TW.UTF-8" "LC_MESSAGES=zh_TW.UTF-8" "LANGUAGE=zh_TW:en" "${pkgs.nemo-with-extensions}/bin/nemo" "--no-desktop"; }

      Mod+Left  { focus-column-left; }
      Mod+Right { focus-column-right; }
      Mod+Up    { focus-workspace-up; }
      Mod+Down  { focus-workspace-down; }

      Super+Alt+Left  { move-column-left; }
      Super+Alt+Right { move-column-right; }
      Super+Alt+Up    { move-window-to-workspace-up; }
      Super+Alt+Down  { move-window-to-workspace-down; }

      Mod+Ctrl+Left  { move-column-left; }
      Mod+Ctrl+Right { move-column-right; }
      Mod+Ctrl+Up    { move-column-to-workspace-up; }
      Mod+Ctrl+Down  { move-column-to-workspace-down; }

      Mod+BracketLeft  { consume-or-expel-window-left; }
      Mod+BracketRight { consume-or-expel-window-right; }
      Mod+R { switch-preset-column-width; }

      Mod+V       { toggle-window-floating; }
      Mod+Shift+V { switch-focus-between-floating-and-tiling; }

      // 最大化視窗欄
      Mod+F { maximize-column; }

      // 最大化視窗
      Mod+Ctrl+F { maximize-window-to-edges; }

      // 全螢幕
      Mod+Shift+F { fullscreen-window; }

      Mod+S repeat=false {
        spawn "noctalia" "msg" "panel-toggle" "launcher";
      }
      Mod+Shift+S repeat=false hotkey-overlay-title="擷取螢幕選取範圍" {
        spawn "noctalia" "msg" "screenshot-region" "--no-confirm-region" "--no-annotate" "--copy-to-clipboard";
      }

      Mod+Q { close-window; }
      Mod+Shift+E repeat=false { quit; }
    }

  include optional=true "${config.xdg.configHome}/niri/noctalia.kdl"
  '';
}
