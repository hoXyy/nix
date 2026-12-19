{ pkgs, ... }:
let
  buttonLayout = "appmenu:close";
in
{
  # GTK look outside Plasma. Plasma syncs its own settings to GTK apps, and these
  # files would fight with that, so this is only imported with Hyprland (home.nix).

  # Cursor for GTK apps and everything that reads the default theme
  home.pointerCursor = {
    enable = true;
    package = pkgs.kdePackages.breeze;
    name = "breeze_cursors";
    size = 24;
    gtk.enable = true;
    dotIcons.enable = false;
  };

  gtk = {
    enable = true;
    font = {
      name = "Adwaita Sans";
      size = 10;
    };
    iconTheme = {
      package = pkgs.kdePackages.breeze-icons;
      name = "breeze-dark";
    };
    gtk3.extraConfig = {
      gtk-application-prefer-dark-theme = true;
      gtk-decoration-layout = buttonLayout;
    };
    gtk4.extraConfig = {
      gtk-application-prefer-dark-theme = true;
      gtk-decoration-layout = buttonLayout;
    };
  };

  dconf.settings."org/gnome/desktop/wm/preferences".button-layout = buttonLayout;
}
