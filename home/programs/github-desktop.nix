{ autoscrollFlag, config, pkgs, ... }:

let
  desktop = pkgs.github-desktop;
  bin = "${config.home.profileDirectory}/bin";
  defaults = pkgs.writeText "github-desktop-defaults.js" ''
    function setDefaultIntegration(type, selectionKey, path, args) {
      const enabled = 'use-custom-' + type;
      if (localStorage.getItem(enabled) === null && localStorage.getItem(selectionKey) === null) {
        localStorage.setItem('custom-' + type, JSON.stringify({ path, arguments: args }));
        localStorage.setItem(enabled, '1');
      }
    }

    setDefaultIntegration('shell', 'shell', '${bin}/kitty', '--directory %TARGET_PATH%');
    setDefaultIntegration('editor', 'externalEditor', '${bin}/codium', '%TARGET_PATH%');
  '';

  githubDesktop = pkgs.symlinkJoin {
    inherit (desktop) name meta;
    paths = [ desktop ];
    nativeBuildInputs = [ pkgs.makeWrapper ];
    postBuild = ''
      app="$out/share/github-desktop/resources/app"
      original="${desktop}/share/github-desktop/resources/app"

      # Electron 依 main.js 所在目錄尋找 index.html。
      cp --remove-destination "$original/main.js" "$app/main.js"
      rm "$app/index.html"
      substitute "$original/index.html" "$app/index.html" \
        --replace-fail '<head>' '<head><script src="nix-defaults.js"></script>'
      ln -s "${defaults}" "$app/nix-defaults.js"

      rm "$out/bin/github-desktop"
      makeWrapper ${pkgs.electron}/bin/electron "$out/bin/github-desktop" \
        --add-flags "${autoscrollFlag}" \
        --add-flags "$app" \
        --run 'if [[ -n "$NIXOS_OZONE_WL" && -n "$WAYLAND_DISPLAY" ]]; then set -- --ozone-platform-hint=auto --enable-features=WaylandWindowDecorations --enable-wayland-ime=true "$@"; fi' \
        --inherit-argv0
    '';
  };
in
{
  home.packages = [ githubDesktop ];
}
