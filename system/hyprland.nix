{
  # Adds the Hyprland session to the login screen.
  # Settings and keybinds are in home/hyprland.nix.
  programs.hyprland.enable = true;

  # KDE's file picker and secrets in oo7; the rest stays as Hyprland sets it up
  xdg.portal.config.hyprland = {
    default = [
      "hyprland"
      "gtk"
    ];
    "org.freedesktop.impl.portal.FileChooser" = [ "kde" ];
    "org.freedesktop.impl.portal.Secret" = [ "oo7-portal" ];
  };
}
