{ config, pkgs, lib, ... }:

{
  xdg.enable = true;

  home.packages = with pkgs; [
    blesh
    bash-completion
  ];

  programs.bash = {
    enable = true;
    enableCompletion = true;

    # 將歷史紀錄移至 XDG State 目錄
    historyFile = "${config.xdg.stateHome}/bash/history";
    historySize = 50000;
    historyFileSize = 100000;

    historyControl = [
      "ignoreboth"
      "erasedups"
    ];

    shellOptions = [
      "histappend"
      "checkwinsize"
      "globstar"
      "extglob"
    ];

    shellAliases = {
      rebuild = "nix flake update llm-agents --refresh --flake /etc/nixos && sudo nixos-rebuild switch --flake /etc/nixos --no-update-lock-file";

      rebuild-test = "sudo nixos-rebuild test --flake /etc/nixos";

      rebuild-boot = "sudo nixos-rebuild boot --flake /etc/nixos";

      update = "nix flake update --flake /etc/nixos";
    };

    initExtra = lib.mkMerge [
      # 在 Starship 之前載入 ble.sh
      (lib.mkOrder 50 ''
        if [[ -t 0 && -t 1 && -t 2 &&
              "$TERM" != "dumb" &&
              "$TERM" != "linux" ]]; then
          source "${pkgs.blesh}/share/blesh/ble.sh" \
            --attach=none \
            --rcfile "${config.xdg.configHome}/blesh/init.sh"
        fi
      '')

      # 在 Starship 初始化完成後啟用 ble.sh
      (lib.mkOrder 2000 ''
        [[ ! ''${BLE_VERSION-} ]] || ble-attach
      '')

      # 自動顯示 Fastfetch
      (lib.mkOrder 1950 ''
        if [[ -t 1 && "$TERM" != "dumb" ]]; then
            fastfetch
        fi
      '')
    ];
  };

  # ble.sh 設定
  xdg.configFile."blesh/init.sh".text = ''
    # Shift + 方向鍵沿用 ble.sh 的選取功能，Ctrl+A 全選目前輸入的指令。
    function ble/widget/my/select-all {
      ble/widget/beginning-of-text
      ble/widget/@marked end-of-text
    }

    ble-bind -m emacs -f C-a my/select-all
    ble-bind -m emacs -f C-z emacs/undo
    ble-bind -m emacs -f C-S-z emacs/redo

    # 讓 Kitty 只在編輯指令時將 Ctrl+Shift+Z 交給 ble.sh。
    if [[ $KITTY_WINDOW_ID ]]; then
      blehook PRECMD+='printf "\e]1337;SetUserVar=in_blesh=MQ==\a"'
      blehook PREEXEC+='printf "\e]1337;SetUserVar=in_blesh\a"'
    fi

    # Syntax highlighting
    bleopt highlight_syntax=1
    bleopt highlight_filename=1
    bleopt highlight_variable=1

    # Autosuggestion and completion
    function my/complete-load-hook {
      bleopt complete_auto_complete=1
      bleopt complete_auto_history=1
      bleopt complete_auto_delay=150
      bleopt complete_menu_complete=1
      bleopt complete_menu_filter=1
      bleopt complete_ambiguous=1

      ble-face auto_complete='fg=242,italic'
    }

    blehook/eval-after-load complete my/complete-load-hook

    # Hide unnecessary markers
    bleopt prompt_eol_mark=
    bleopt exec_errexit_mark=
    bleopt exec_elapsed_mark=
    bleopt exec_exit_mark=
  '';
}
