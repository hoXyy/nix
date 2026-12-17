{
  # Adds the Hyprland session to the login screen, next to Umbriel.
  # Settings and keybinds are in home/hyprland.nix. To remove it, drop this file from
  # configuration.nix and home/hyprland.nix from home.nix.
  programs.hyprland.enable = true;

  # Same as for Umbriel: KDE's file picker, secrets in oo7
  xdg.portal.config.hyprland = {
    default = [
      "hyprland"
      "gtk"
    ];
    "org.freedesktop.impl.portal.FileChooser" = [ "kde" ];
    "org.freedesktop.impl.portal.Secret" = [ "oo7-portal" ];
  };
}
