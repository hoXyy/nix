{ inputs, pkgs, ... }:
{
  imports = [ inputs.noctalia-greeter.nixosModules.default ];

  # Login screen. Runs on greetd; remembers the last session picked.
  # All options: https://docs.noctalia.dev/greeter/configuration/
  services.displayManager.noctalia-greeter = {
    enable = true;
    # Lets Noctalia update the look of the login screen without a password, and nothing else.
    passwordless-sync-users = [ "hoxi" ];
    settings = {
      user.default = "hoxi";
      clock.position = "top-center"; # the default spot covers the middle of the wallpaper

      appearance = {
        # Colors and wallpaper are copied over by Noctalia whenever they change
        # (`greeter_sync` in home/umbriel.nix). Setting them here would override that.
        scheme = "Synced";
        theme_mode = "dark";
        corner_radius_scale = 0.0;
        font_family = "JetBrainsMono Nerd Font";
        scheme_selector_position = "hidden";
      };

      # Same as in home/umbriel.nix
      output = {
        layout = "HDMI-A-1:0,0; eDP-1:3072,528";
        scales = "HDMI-A-1:1.25; eDP-1:1";
        refresh_rate = "HDMI-A-1:120; eDP-1:165";
      };
      keyboard.layout = "pl";
      pointer = {
        accel_profile = "flat";
        accel_speed = 0.4;
      };
      cursor = {
        theme = "breeze_cursors";
        size = 24;
        path = "${pkgs.kdePackages.breeze}/share/icons";
      };
    };
  };
}
