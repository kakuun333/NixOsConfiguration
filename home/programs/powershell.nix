{ pkgs, ... }:

{
  home.packages = [
    pkgs.powershell
  ];

  xdg.configFile."powershell/Microsoft.PowerShell_profile.ps1".text = ''
    # Starship
    Invoke-Expression (& '${pkgs.starship}/bin/starship' init powershell)

    # PSReadLine
    Import-Module PSReadLine

    Set-PSReadLineOption -EditMode Windows
    Set-PSReadLineOption -PredictionSource History
    Set-PSReadLineOption -PredictionViewStyle InlineView

    # 只在 PSReadLine 讀取指令時，讓 Kitty 將 Ctrl+Shift+Z 轉成 Ctrl+Y。
    if ($env:KITTY_WINDOW_ID) {
      function PSConsoleHostReadLine {
        $lastRunStatus = $?
        [Console]::Write("`e]1337;SetUserVar=in_psreadline=MQ==`a")
        try {
          [Microsoft.PowerShell.PSConsoleReadLine]::ReadLine($Host.Runspace, $ExecutionContext, $lastRunStatus)
        } finally {
          [Console]::Write("`e]1337;SetUserVar=in_psreadline`a")
        }
      }
    }

    # Windows 模式已支援 Ctrl+A 和 Shift+左右鍵，補上選取至行首、行尾。
    Set-PSReadLineKeyHandler -Key Shift+UpArrow -Function SelectBackwardsLine
    Set-PSReadLineKeyHandler -Key Shift+DownArrow -Function SelectLine

    # Autocompletion
    Set-PSReadLineKeyHandler -Key Tab -Function MenuComplete
    Set-PSReadLineKeyHandler -Key RightArrow -Function ForwardChar

    # History search
    Set-PSReadLineKeyHandler -Key UpArrow -Function HistorySearchBackward
    Set-PSReadLineKeyHandler -Key DownArrow -Function HistorySearchForward

    # Syntax highlighting
    Set-PSReadLineOption -Colors @{
      Command          = "#a6e22e"
      Parameter        = "#fd971f"
      String           = "#e6db74"
      Variable         = "#66d9ef"
      Number           = "#ae81ff"
      Comment          = "#75715e"
      Operator         = "#f92672"
      Error            = "#f92672"
      InlinePrediction = "#75715e"
    }
  '';
}
