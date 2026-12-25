{
  # All options: https://ghostty.org/docs/config/reference
  programs.ghostty = {
    enable = true;
    settings = {
      # Explicit, so a Ghostty that inherited Steam's environment (SHELL=/bin/bash),
      # e.g. opened from a "Browse local files" Dolphin, still starts zsh.
      command = "/run/current-system/sw/bin/zsh";
      # Colors from Noctalia (`theme` in home/noctalia.nix), and niri draws the border
      # so no title bar is needed.
      theme = "noctalia";
      window-decoration = "none";
      # Plasma: Konsole's default colors, instead of the two above
      # theme = "Breeze";
      font-family = "JetBrainsMono Nerd Font";
      font-size = 11;
      # Servers don't know Ghostty's terminal type, so make ssh handle it.
      shell-integration-features = "ssh-env,ssh-terminfo";
    };
  };
}
