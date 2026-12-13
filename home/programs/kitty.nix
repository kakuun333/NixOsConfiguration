{ ... }:

{
  programs.kitty = {
    enable = true;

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