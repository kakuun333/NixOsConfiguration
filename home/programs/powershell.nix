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