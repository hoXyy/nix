{ inputs, lib, ... }:
let
  noctalia = command: "spawn noctalia msg ${command}";

  # Don't repeat the action while the key is held.
  once = action: {
    inherit action;
    repeat = false;
  };

  # Keep working on the lock screen.
  whenLocked = action: {
    inherit action;
    allow_when_locked = true;
  };

  # Mod+1..9 switches workspace on the current monitor, Mod+Shift+1..9 moves the window there.
  workspaceBinds = lib.mergeAttrsList (
    map (
      n:
      let
        i = toString n;
      in
      {
        "Mod+${i}" = "workspace-switch --index ${i}";
        "Mod+Shift+${i}" = "window-move-to-workspace --index ${i}";
      }
    ) (lib.range 1 9)
  );
in
{
  imports = [
    inputs.umbriel.homeModules.default
    inputs.noctalia.homeModules.default
  ];

  # All options: https://docs.noctalia.dev/umbriel/
  # This isn't checked at build time; run `umbriel config validate` after editing.
  programs.umbriel = {
    enable = true;
    settings = {
      general = {
        # Not a systemd service, as that would start it in Plasma too.
        autostart = [ "noctalia" ];
        # X11 apps and games see the real 4K resolution instead of an upscaled 3072x1728.
        xwayland_native_resolution = true;
        xwayland_primary_output = "HDMI-A-1";
      };

      # Plasma sets these up itself; without them KDE apps lose their theme
      # and Dolphin can't find apps for "Open with".
      environment = {
        QT_QPA_PLATFORMTHEME = "kde";
        XDG_MENU_PREFIX = "plasma-";
        NIXOS_OZONE_WL = "1";
      };

      output = {
        "HDMI-A-1" = {
          mode = "3840x2160@120";
          position = [
            0
            0
          ];
          scale = 1.25;
          vrr = "fullscreen";
          focus_at_startup = true;
        };
        "eDP-1" = {
          mode = "1920x1200@165";
          position = [
            3072
            528
          ];
          scale = 1.0;
        };
      };

      input = {
        keyboard = {
          layout = "pl";
          numlock_toggle = true;
        };
        cursor.theme = "Adwaita";
        # Same as in home/plasma.nix
        device = [
          {
            name = "Razer Razer DeathAdder V3";
            accel_profile = "flat";
            sensitivity = 0.4;
          }
        ];
      };

      appearance = {
        prefer_no_csd = true;
        border_width = 2;
        corner_radius = 0;
        blur.radius = 3;
      };

      # Colors, written by Noctalia whenever the wallpaper changes
      include.optional.files = [ "noctalia.toml" ];

      layout = {
        mode = "scrolling";
        extent_presets = [
          0.333
          0.5
          0.667
        ];
        scrolling.default_extent_fraction = 0.5;
        struts = {
          left = 8;
          right = 8;
          top = 8;
          bottom = 8;
        };
      };

      # Ignored while the focused window on that monitor is fullscreen.
      hot_corners.top_left = {
        enabled = true;
        delay_ms = 500;
        action = "overview-open";
      };

      # Replaces all of Umbriel's default keybinds. Mod is Super.
      keybinds = workspaceBinds // {
        # Apps and session
        "Mod" = noctalia "panel-toggle launcher";
        "Mod+Return" = once "spawn ghostty";
        "Mod+E" = once "spawn dolphin";
        "Mod+C" = once (noctalia "panel-toggle control-center");
        "Mod+Q" = once "window-close";
        "Mod+Alt+L" = once (noctalia "session lock");
        "Mod+Escape" = "session-quit";
        # Frees the keyboard from apps that grab every shortcut.
        "Mod+Shift+Escape" = once "shortcuts-inhibit-toggle" // {
          allow_when_inhibited = true;
        };
        "Print" = once (noctalia "screenshot-region");
        "Shift+Print" = once (noctalia "screenshot-fullscreen");
        "Alt+Tab" = noctalia "window-switcher hold";
        "Alt+Shift+Tab" = noctalia "window-switcher hold reverse";

        # Focus
        "Mod+Tab" = once "overview-toggle";
        # Up/down go through the windows in a column first, then to the next workspace.
        "Mod+A" = "window-focus-left";
        "Mod+D" = "window-focus-right";
        "Mod+W" = "window-focus-or-workspace-up";
        "Mod+S" = "window-focus-or-workspace-down";
        "Mod+Left" = "window-focus-left";
        "Mod+Right" = "window-focus-right";
        "Mod+Up" = "window-focus-up";
        "Mod+Down" = "window-focus-down";
        "Mod+WheelUp" = "window-focus-left";
        "Mod+WheelDown" = "window-focus-right";

        # Move windows
        "Mod+Shift+A" = "column-move-left";
        "Mod+Shift+D" = "column-move-right";
        "Mod+Shift+W" = "window-move-or-workspace-up";
        "Mod+Shift+S" = "window-move-or-workspace-down";
        "Mod+Shift+Left" = "column-move-left";
        "Mod+Shift+Right" = "column-move-right";
        "Mod+Shift+Up" = "window-move-up";
        "Mod+Shift+Down" = "window-move-down";
        "Mod+Comma" = "window-consume-left";
        "Mod+Period" = "window-consume-right";

        # Window size and state
        "Mod+F" = once "window-toggle-maximize"; # keeps the gaps and bar
        "Mod+Shift+F" = once "window-toggle-fullscreen";
        "Mod+M" = once "window-toggle-maximize-to-edges";
        "Mod+T" = once "window-toggle-floating";
        "Mod+P" = once "window-toggle-pinned";
        "Mod+G" = once "column-toggle-tabbed";
        "Mod+R" = "window-cycle-primary-extent";
        "Mod+Minus" = "window-modify-primary-extent -0.02";
        "Mod+Equal" = "window-modify-primary-extent +0.02";

        # Scratchpad
        "Mod+Space" = "scratchpad-toggle";
        "Mod+Shift+Space" = once "window-move-to-scratchpad";
        "Mod+Ctrl+Space" = once "window-restore-from-scratchpad";

        # Media keys, through Noctalia so its popups show
        "XF86AudioRaiseVolume" = whenLocked (noctalia "volume-up");
        "XF86AudioLowerVolume" = whenLocked (noctalia "volume-down");
        "XF86AudioMute" = whenLocked (noctalia "volume-mute") // {
          repeat = false;
        };
        "XF86AudioPlay" = whenLocked (noctalia "media toggle") // {
          repeat = false;
        };
        "XF86AudioNext" = whenLocked (noctalia "media next");
        "XF86AudioPrev" = whenLocked (noctalia "media previous");
        "XF86MonBrightnessUp" = whenLocked (noctalia "brightness-up");
        "XF86MonBrightnessDown" = whenLocked (noctalia "brightness-down");
      };

      window_rule = [
        {
          match.app_id = "^dev[.]noctalia[.]Noctalia$";
          default_floating = true;
          default_floating_size_px = {
            width = 1020;
            height = 900;
          };
        }
        {
          match.app_id = "^dev[.]noctalia[.]UmbrielSharePicker$";
          default_floating = true;
          default_floating_size_px = {
            width = 800;
            height = 600;
          };
        }
        {
          match.app_id = "^dev[.]noctalia[.]UmbrielShortcuts$";
          default_floating = true;
          default_floating_size_px = {
            width = 940;
            height = 640;
          };
        }
        {
          match.title = "^(Picture-in-Picture|Picture in picture)$";
          default_floating = true;
          default_position = {
            x = 20;
            y = 20;
            anchor = "bottom_right";
          };
        }
      ];

      # Notifications and volume popups are left out on purpose: blur there turns off
      # direct scanout in games (https://github.com/noctalia-dev/umbriel/issues/623).
      layer_rule = [
        {
          match.namespace = "^noctalia-(bar-[^\"]+|dock|panel|attached-panel)$";
          blur = true;
          blur_ignore_alpha = 0.4;
          blur_popups = true;
        }
      ];
    };
  };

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
            "umbriel"
            "hyprland"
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
            "edge"
          ];
        };
      };
      widget = {
        # Workspace numbers, each followed by the icons of the apps open in it.
        taskbar = {
          group_by_workspace = true;
          group_single_icon_per_app = false;
          label_source = "name"; # Hyprland numbers the laptop's workspaces 11-19, but names them 1-9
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
