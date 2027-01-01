# GTK apps under niri. Plasma syncs its own settings to them, in the same files.
{
  config,
  lib,
  pkgs,
  ...
}:
let
  buttonLayout = "appmenu:close";
in
{
  config = lib.mkIf (config.my.desktop == "niri") {
    # Enable Adwaita cursors as the fallback
    xdg.icons.fallbackCursorThemes = [ "Adwaita" ];

    home-manager.users.hoxi = {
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

      # Other desktops write their own versions of these, so overwrite whatever's there.
      # Otherwise the switch fails once there's already an old backup.
      gtk.gtk2.force = true;
      xdg.configFile = {
        "gtk-3.0/settings.ini".force = true;
        "gtk-4.0/settings.ini".force = true;
        "gtk-3.0/gtk.css".force = true;
        "gtk-4.0/gtk.css".force = true;
      };

      dconf.settings."org/gnome/desktop/wm/preferences".button-layout = buttonLayout;
    };
  };
}
