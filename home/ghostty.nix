{
  # All options: https://ghostty.org/docs/config/reference
  # Colors come from Noctalia, see `theme` in home/noctalia.nix.
  programs.ghostty = {
    enable = true;
    settings = {
      # Explicit, so a Ghostty that inherited Steam's environment (SHELL=/bin/bash),
      # e.g. opened from a "Browse local files" Dolphin, still starts zsh.
      command = "/run/current-system/sw/bin/zsh";
      theme = "noctalia";
      font-family = "JetBrainsMono Nerd Font";
      font-size = 11;
      # Hyprland draws the border; no title bar needed.
      window-decoration = "none";
      # Servers don't know Ghostty's terminal type, so make ssh handle it.
      shell-integration-features = "ssh-env,ssh-terminfo";
    };
  };
}
