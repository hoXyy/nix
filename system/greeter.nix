{ inputs, pkgs, ... }:
{
  imports = [ inputs.noctalia-greeter.nixosModules.default ];

  # Login screen. Runs on greetd; remembers the last session picked.
  # All options: https://docs.noctalia.dev/greeter/configuration/
  services.displayManager.noctalia-greeter = {
    enable = true;
    settings = {
      user.default = "hoxi";
      clock.position = "top-center"; # the default spot covers the wallpaper's face

      appearance = {
        # Catppuccin Mocha Mauve. "Synced" means the palette below; the built-in
        # schemes ignore corner_radius_scale and font_family.
        scheme = "Synced";
        theme_mode = "dark";
        corner_radius_scale = 0.0;
        font_family = "JetBrainsMono Nerd Font";
        scheme_selector_position = "hidden";
        palette = {
          primary = "#cba6f7";
          on_primary = "#11111b";
          secondary = "#fab387";
          on_secondary = "#11111b";
          tertiary = "#94e2d5";
          on_tertiary = "#11111b";
          error = "#f38ba8";
          on_error = "#11111b";
          surface = "#1e1e2e";
          on_surface = "#cdd6f4";
          surface_variant = "#313244";
          on_surface_variant = "#a3b4eb";
          outline = "#4c4f69";
          shadow = "#11111b";
          hover = "#94e2d5";
          on_hover = "#11111b";
        };
        wallpaper = {
          path = "${../home/wallpaper.png}";
          fill_mode = "crop";
        };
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
