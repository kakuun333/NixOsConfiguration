{ pkgs, inputs, ... }:

let
  office =
    inputs.office365.packages.${pkgs.stdenv.hostPlatform.system};

  officeEnv = {
    MS365_LANG = "zh-tw";
    MS365_WAYLAND = "1";
    MS365_RUNNER = "ge";
    MS365_EDITION = "64";
    MS365_WINETRICKS = "corefonts msxml6 riched20 gdiplus webview2";
  };

  officeSetup = pkgs.writeShellApplication {
    name = "ms365-setup";

    runtimeInputs = [
      office.ms365
      pkgs.coreutils
      pkgs.gnugrep
    ];

    runtimeEnv = officeEnv;

    text = ''
      cd "$HOME"

      prefix="''${MS365_PREFIX:-''${MS365_HOME:-$HOME/.local/share/ms365}/prefix}"
      logfile="$prefix/winetricks.log"
      marker="$prefix/.ms365-winetricks"

      read -r -a verbs <<< "$MS365_WINETRICKS"

      for verb in "''${verbs[@]}"; do
        if [ -f "$logfile" ] && grep -Fxq "$verb" "$logfile"; then
          echo "[ms365-setup] Skipping $verb (already installed)"
        else
          echo "[ms365-setup] Installing $verb"
          ms365 winetricks -q "$verb"
        fi
      done

      # Verify all dependencies before marking them as installed.
      for verb in "''${verbs[@]}"; do
        if ! grep -Fxq "$verb" "$logfile"; then
          echo "[ms365-setup] Failed to verify $verb" >&2
          exit 1
        fi
      done

      printf '%s' "$MS365_WINETRICKS" > "$marker"

      exec ms365 install "$@"
    '';
  };
in
{
  home.packages = [
    office.ms365
    officeSetup
  ];

  home.sessionVariables = officeEnv;
}