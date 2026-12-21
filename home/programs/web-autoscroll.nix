{ lib, pkgs, ... }:

let
  flag = "--enable-blink-features=MiddleClickAutoscroll";
  # Chromium 在捲動原點使用 all-scroll，移動後則使用對應方向的游標。
  cursors = [
    "all-scroll"
    "n-resize" "s-resize" "e-resize" "w-resize"
    "ne-resize" "nw-resize" "se-resize" "sw-resize"
  ];
in
{
  _module.args.autoscrollFlag = flag;

  xdg.dataFile = lib.listToAttrs (map (name:
    lib.nameValuePair "icons/default/cursors/${name}" {
      source = "${pkgs.adwaita-icon-theme}/share/icons/Adwaita/cursors/${name}";
    }
  ) cursors);

  home.sessionVariables = {
    QTWEBENGINE_CHROMIUM_FLAGS = flag;
    WEBVIEW2_ADDITIONAL_BROWSER_ARGUMENTS = flag;
  };

  home.packages = [
    (pkgs.discord.override { enableAutoscroll = true; })
    (pkgs.symlinkJoin {
      name = "chatgpt-with-autoscroll";
      paths = [ pkgs.chatgpt ];
      nativeBuildInputs = [ pkgs.makeWrapper ];
      postBuild = ''
        wrapProgram "$out/bin/chatgpt" --add-flags "${flag}"
      '';
    })
  ];
}
