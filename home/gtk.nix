{ pkgs, ... }:
let
  buttonLayout = "appmenu:close";
in
{
  # GTK look outside Plasma. Plasma syncs its own settings to GTK apps, and these
  # files would fight with that, so this is only imported with niri (home.nix).

  # Cursor for GTK apps and everything that reads the default theme
  home.pointerCursor = {
    enable = true;
    package = pkgs.adwaita-icon-theme;
    name = "Adwaita";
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
    # Colors, written by Dux
    gtk3.extraCss = ''@import url("dank-colors.css");'';
    gtk4.extraCss = ''@import url("dank-colors.css");'';
    gtk3.extraConfig = {
      gtk-application-prefer-dark-theme = true;
      gtk-decoration-layout = buttonLayout;
    };
    gtk4.extraConfig = {
      gtk-application-prefer-dark-theme = true;
      gtk-decoration-layout = buttonLayout;
    };
  };

  # Plasma writes its own versions of these, so overwrite them when switching over.
  # Otherwise the switch fails once there's already an old backup.
  gtk.gtk2.force = true;
  xdg.configFile = {
    "gtk-3.0/settings.ini".force = true;
    "gtk-4.0/settings.ini".force = true;
    # Noctalia left its own here
    "gtk-3.0/gtk.css".force = true;
    "gtk-4.0/gtk.css".force = true;
  };

  dconf.settings."org/gnome/desktop/wm/preferences".button-layout = buttonLayout;
}
