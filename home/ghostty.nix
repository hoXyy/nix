{
  programs.ghostty = {
    enable = true;

    settings = {
      theme = "alacritty-breeze";
      background-opacity = 0.9;
      window-padding-x = 12;
      window-padding-y = 12;
      window-padding-balance = true;
      font-size = 11;
    };

    themes.alacritty-breeze = {
      background = "#151b21";
      foreground = "#eff0f1";
      palette = [
        # normal
        "0=#151b21"
        "1=#ed1515"
        "2=#7ea64b"
        "3=#f67400"
        "4=#1d99f3"
        "5=#9b59b6"
        "6=#e3ffc2"
        "7=#eff0f1"
        # bright
        "8=#7f8c8d"
        "9=#c0392b"
        "10=#6eb63f"
        "11=#fdbc4b"
        "12=#3daee9"
        "13=#8e44ad"
        "14=#8dbd55"
        "15=#fcfcfc"
      ];
    };
  };
}
