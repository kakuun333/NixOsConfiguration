{ pkgs, ... }:

{
  i18n.inputMethod = {
    enable = true;
    type = "fcitx5";

    fcitx5 = {
      waylandFrontend = true;

      addons = with pkgs; [
        fcitx5-chewing
        fcitx5-mozc-ut
        fcitx5-gtk
      ];

      settings = {
        inputMethod = {
          GroupOrder."0" = "Default";

          "Groups/0" = {
            Name = "Default";
            "Default Layout" = "us";
            DefaultIM = "chewing";
          };

          "Groups/0/Items/0".Name = "keyboard-us";
          "Groups/0/Items/1".Name = "chewing";
          "Groups/0/Items/2".Name = "mozc";
        };

        globalOptions = {
          Hotkey = {
            EnumerateWithTriggerKeys = false;
            EnumerateSkipFirst = false;

            EnumerateGroupForwardKeys = "";
            EnumerateGroupBackwardKeys = "";
          };

          "Hotkey/EnumerateForwardKeys"."0" = "Super+space";
          "Hotkey/EnumerateBackwardKeys"."0" = "Super+Shift+space";

          Behavior = {
            ActiveByDefault = false;
            ShareInputState = "All";
            ShowInputMethodInformation = true;
          };
        };
      };
    };
  };

  environment.sessionVariables = {
    GLFW_IM_MODULE = "ibus";
    QT_IM_MODULES = "wayland;fcitx";
    SDL_IM_MODULE = "fcitx";
  };
}