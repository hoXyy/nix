{ inputs, ... }:
{
  imports = [ inputs.noctalia.homeModules.default ];

  # Defaults only: changes made in Noctalia's settings window are saved separately and win.
  # All options: https://docs.noctalia.dev/noctalia/configuration/
  programs.noctalia = {
    enable = true;
    settings = {
      # Colors generated from the wallpaper, for the shell and the apps below.
      theme = {
        mode = "dark";
        source = "wallpaper";
        wallpaper_scheme = "m3-content";
        # Keeps red red and green green in terminals
        terminal_colors = "standard";
        # List them all with `noctalia theme --list-templates`
        templates = {
          builtin_ids = [
            "niri"
            "ghostty"
            "kcolorscheme"
            "gtk3"
            "gtk4"
          ];
          community_ids = [
            "zed"
          ];
        };
      };
      wallpaper = {
        enabled = true;
        default.path = "${./wallpaper.png}";
      };
      backdrop.enabled = true; # blurred, behind the workspaces in niri's overview

      location.auto_locate = true;
      weather.enabled = true;

      bar = {
        order = [ "default" ];
        default = {
          position = "top";
          thickness = 30;
          margin_ends = 0;
          padding = 0;
          radius = 0;
          concave_edge_corners = false;
          shadow = false;
          background_opacity = 0.85;
          widget_spacing = 14;
          scale = 1.1;
          font_family = "JetBrainsMono Nerd Font";
          color = "on_surface";
          start = [ "taskbar" ];
          center = [
            "clock"
            "weather"
          ];
          end = [
            "tray"
            "keyboard_layout"
            "network"
            "volume"
            "battery"
            "session"
            "edge"
          ];
        };
      };
      widget = {
        # Workspace numbers, each followed by the icons of the apps open in it.
        taskbar = {
          group_by_workspace = true;
          group_single_icon_per_app = false;
          label_source = "id"; # position on the monitor, same as in the keybinds
          workspace_label_placement = "inside";
          workspace_group_capsule = false;
          capsule_radius = 0;
          font_scale = 1.45; # the numbers are tiny by default
          focused_color = "primary";
          occupied_color = "#00000000";
          empty_color = "#00000000";
        };
        clock = {
          format = "{:%a %d %b %H:%M}";
          anchor = true;
        };
        weather.show_condition = false;
        keyboard_layout.show_glyph = false;
        network.show_label = false;
        battery.icon_color = "primary";
        edge = {
          type = "spacer";
          length = 10;
        };
      };

      osd.kinds.media = false;

      shell = {
        panel.launcher_placement = "attached"; # docked to the bar
        # Square corners, like the windows
        corner_radius_scale = 0.0;
        circular_avatar = false;
        avatar_path = "${./avatar.jpg}";
        # Plasma's password prompt only runs in Plasma.
        polkit_agent = true;
        # Keep the login screen's colors and wallpaper the same as here
        greeter_sync.auto_sync = true;
      };
    };
  };
}
