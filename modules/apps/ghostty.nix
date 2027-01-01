{ config, lib, ... }:
let
  plasma = config.my.desktop == "plasma";
in
{
  # Default terminal
  xdg.terminal-exec = {
    enable = true;
    settings = {
      default = [ "com.mitchellh.ghostty.desktop" ];
      KDE = lib.mkIf plasma [ "com.mitchellh.ghostty.desktop" ];
    };
  };

  home-manager.users.hoxi =
    {
      config,
      lib,
      ...
    }:
    {
      # All options: https://ghostty.org/docs/config/reference
      programs.ghostty = {
        enable = true;
        settings = {
          # Explicit, so a Ghostty that inherited Steam's environment (SHELL=/bin/bash),
          # e.g. opened from a "Browse local files" Dolphin, still starts zsh.
          command = "/run/current-system/sw/bin/zsh";
          font-family = "JetBrainsMono Nerd Font";
          font-size = 11;
          # Servers don't know Ghostty's terminal type, so make ssh handle it.
          shell-integration-features = "ssh-env,ssh-terminfo";
          window-padding-x = 4;
          window-padding-y = 4;
          window-padding-color = "extend";
        }
        // (
          if plasma then
            { theme = "Breeze"; } # Konsole's default colors
          else
            {
              # Colors from Dux (modules/desktop/dux), and niri draws the border
              # so no title bar is needed.
              theme = "dankcolors";
              window-decoration = "none";
            }
        );
      };

      # Home Manager checks the config when it changes. Dux only writes the theme once it has
      # run, so on a new install that check fails: show the error, but don't fail the switch.
      xdg.configFile."ghostty/config".onChange = lib.mkForce ''
        ${lib.getExe config.programs.ghostty.package} +validate-config --config-file=${config.xdg.configHome}/ghostty/config || :
      '';
    };
}
