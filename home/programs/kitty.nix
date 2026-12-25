{ ... }:

{
  programs.kitty = {
    enable = true;

    # 在 Neovim 編輯文字時，將複製與貼上快捷鍵交給編輯器。
    extraConfig = ''
      map --when-focus-on var:in_nvim ctrl+shift+c
      map --when-focus-on var:in_nvim ctrl+shift+v

      # 編輯指令時將重做交給 shell，PSReadLine 的 Windows 模式使用 Ctrl+Y。
      map --when-focus-on var:in_blesh ctrl+shift+z
      map --when-focus-on var:in_psreadline ctrl+shift+z send_key ctrl+y
    '';

    font = {
      name = "JetBrainsMono Nerd Font";
      size = 12;
    };

    settings = {
      env = "LC_MESSAGES=en_US.UTF-8";

      # 隱藏標題列及視窗裝飾
      hide_window_decorations = "yes";

      # 背景透明度
      background_opacity = "0.80";

      # 視窗內距
      window_padding_width = 10;

      # 關閉視窗時不詢問
      confirm_os_window_close = 0;

      # 游標樣式
      cursor_shape = "beam";

      # 停用提示音
      enable_audio_bell = false;
    };
  };
}
