{
  config,
  lib,
  osConfig,
  pkgs,
  ...
}:
let
  noctalia = command: {
    spawn = [
      "noctalia"
      "msg"
    ]
    ++ lib.splitString " " command;
  };

  # Adds the same properties to a set of keybinds
  withProps = props: lib.mapAttrs (_: action: props // { inherit action; });

  # Mod+1..9 switches workspace on the current monitor, Mod+Shift+1..9 moves the window there.
  workspaceBinds = lib.mergeAttrsList (
    map (n: {
      "Mod+${toString n}".focus-workspace = n;
      "Mod+Shift+${toString n}".move-window-to-workspace = n;
    }) (lib.range 1 9)
  );
in
{
  imports = [ ./niri-binds.nix ];

  # Noctalia (bar, launcher, colors, ...) is in home/noctalia.nix.
  # All options: https://niri-wm.github.io/niri/Configuration:-Introduction.html
  wayland.windowManager.niri = {
    enable = true;
    # The session, its systemd units and portals come from system/niri.nix.
    # The package is only here to check the config when building.
    package = osConfig.programs.niri.package;
    systemd.enable = false;
    portalPackage = null;

    settings = {
      input = {
        keyboard = {
          xkb.layout = "pl";
          numlock = { };
        };
        # niri can't set up single devices, so this is for every mouse
        mouse = {
          accel-profile = "flat";
          accel-speed = 0.4;
        };
        touchpad = {
          tap = { };
          dwt = { }; # off while typing
        };
      };

      layout = {
        # 8 between windows, and 8 more from the struts makes it 16 around the edges
        gaps = 8;
        struts = {
          left = 8;
          right = 8;
          top = 8;
          bottom = 8;
        };
        default-column-width.proportion = 0.5;
        preset-column-widths._children = [
          { proportion = 0.33333; }
          { proportion = 0.5; }
          { proportion = 0.66667; }
        ];
        focus-ring.off = { };
        border.width = 2; # colors come from Noctalia, see extraConfig
        shadow = {
          on = { };
          softness = 10;
          spread = 0;
          offset._props = {
            x = 2;
            y = 2;
          };
          color = "#0000007f";
        };
      };

      cursor = {
        xcursor-theme = config.home.pointerCursor.name;
        xcursor-size = config.home.pointerCursor.size;
      };

      blur.passes = 2;

      prefer-no-csd = { }; # no title bars
      hotkey-overlay.skip-at-startup = { };
      gestures.hot-corners.off = { };

      # Lets clicking a notification in Noctalia focus the app
      debug.honor-xdg-activation-with-invalid-serial = { };

      _children = [
        { spawn-at-startup = "noctalia"; }

        {
          output = {
            _args = [ "HDMI-A-1" ];
            mode = "3840x2160@120";
            scale = 1.25;
            position._props = {
              x = 0;
              y = 0;
            };
            variable-refresh-rate._props.on-demand = true;
            focus-at-startup = { };
          };
        }
        {
          output = {
            _args = [ "eDP-1" ];
            mode = "1920x1200@165";
            scale = 1;
            position._props = {
              x = 3072;
              y = 528;
            };
            variable-refresh-rate._props.on-demand = true;
          };
        }

        {
          window-rule = {
            variable-refresh-rate = "fullscreen-only";
            on-xdg-activate = "focus";
          };
        }
        {
          window-rule = {
            match._props.app-id = "^dev[.]noctalia[.]Noctalia$";
            open-floating = true;
            default-column-width.fixed = 1020;
            default-window-height.fixed = 900;
          };
        }
        {
          window-rule = {
            match._props.title = "^(Picture-in-Picture|Picture in picture)$";
            open-floating = true;
            default-floating-position._props = {
              x = 20;
              y = 20;
              relative-to = "bottom-right";
            };
          };
        }
        {
          window-rule = {
            match._props.app-id = "^org[.]livesplit[.]LiveSplitOne$";
            open-floating = true;
          };
        }
        {
          # Steam puts its notifications in the corner itself, which X11 apps can't do in niri
          window-rule = {
            match._props = {
              app-id = "^steam$";
              title = "^notificationtoasts_[0-9]+_desktop$";
            };
            open-focused = false;
            default-floating-position._props = {
              x = 10;
              y = 10;
              relative-to = "bottom-right";
            };
          };
        }

        # Noctalia asks for blur itself. This blurs the windows behind it, not just the wallpaper.
        {
          layer-rule = {
            match._props.namespace = "^noctalia-(bar-.+|notification|dock|panel|attached-panel|osd)$";
            background-effect.xray = false;
          };
        }
        # Blurred wallpaper behind the workspaces in the overview
        {
          layer-rule = {
            match._props.namespace = "^noctalia-backdrop";
            place-within-backdrop = true;
          };
        }
      ];
    };

    binds =
      withProps { repeat = false; } (
        workspaceBinds
        // {
          # Apps and session
          "Mod+Return".spawn = "ghostty";
          "Mod+E".spawn = "dolphin";
          "Mod+C" = noctalia "panel-toggle control-center";
          "Mod+Q" = "close-window";
          "Mod+Alt+L" = noctalia "session lock";
          "Mod+Escape" = noctalia "panel-toggle session";
          "Print" = "screenshot";
          "Shift+Print" = "screenshot-screen";
          "Alt+Print" = "screenshot-window";

          # Alt+Tab is niri's own window switcher, on by default
          "Mod+Tab" = "toggle-overview";

          # Window size and state
          "Mod+F" = "maximize-column"; # keeps the gaps and bar
          "Mod+Shift+F" = "fullscreen-window";
          "Mod+Ctrl+F" = "toggle-windowed-fullscreen";
          "Mod+M" = "maximize-window-to-edges";
          "Mod+T" = "toggle-window-floating";
        }
      )
      // {
        # On release, and only if nothing else was pressed
        "Mod" = {
          on = "release";
          action = noctalia "panel-toggle launcher";
        };

        # Frees the keyboard from apps that grab every shortcut
        "Mod+Shift+Escape" = {
          repeat = false;
          allow-inhibiting = false;
          action = "toggle-keyboard-shortcuts-inhibit";
        };

        # Mutes the mic in Discord and still deletes. niri can't trigger an app's global
        # shortcut from a bind, and swallows the key if the app gets it directly. So this
        # taps F19, which is Discord's "Toggle Mute" shortcut (see dconf below).
        # F19 because the default keymap turns F13-F18 and F20-F24 into other keys.
        "Delete" = {
          pass-through = true;
          repeat = false;
          allow-inhibiting = false;
          # 189 is KEY_F19: press, release
          action.spawn = [
            (lib.getExe pkgs.ydotool)
            "key"
            "189:1"
            "189:0"
          ];
        };
      }
      // withProps { cooldown-ms = 150; } {
        "Mod+WheelScrollUp" = "focus-column-right";
        "Mod+WheelScrollDown" = "focus-column-left";
      }
      # Repeat while held
      // {
        # Focus. Up and down go through the windows in a column first, then to the next workspace.
        "Mod+A" = "focus-column-left";
        "Mod+D" = "focus-column-right";
        "Mod+W" = "focus-window-or-workspace-up";
        "Mod+S" = "focus-window-or-workspace-down";
        "Mod+Left" = "focus-column-left";
        "Mod+Right" = "focus-column-right";
        "Mod+Up" = "focus-window-up";
        "Mod+Down" = "focus-window-down";

        # Move windows
        "Mod+Shift+A" = "move-column-left";
        "Mod+Shift+D" = "move-column-right";
        "Mod+Shift+W" = "move-window-up-or-to-workspace-up";
        "Mod+Shift+S" = "move-window-down-or-to-workspace-down";
        "Mod+Shift+Left" = "move-column-left";
        "Mod+Shift+Right" = "move-column-right";
        "Mod+Shift+Up" = "move-window-up";
        "Mod+Shift+Down" = "move-window-down";
        # Into the column next to it, or out of the one it's in
        "Mod+Comma" = "consume-or-expel-window-left";
        "Mod+Period" = "consume-or-expel-window-right";

        "Mod+R" = "switch-preset-column-width";
        "Mod+Minus".action.set-column-width = "-2%";
        "Mod+Equal".action.set-column-width = "+2%";
      }
      # Media keys, through Noctalia so its popups show
      // withProps { allow-when-locked = true; } {
        "XF86AudioRaiseVolume" = noctalia "volume-up";
        "XF86AudioLowerVolume" = noctalia "volume-down";
        "XF86AudioNext" = noctalia "media next";
        "XF86AudioPrev" = noctalia "media previous";
        "XF86MonBrightnessUp" = noctalia "brightness-up";
        "XF86MonBrightnessDown" = noctalia "brightness-down";
      }
      //
        withProps
          {
            allow-when-locked = true;
            repeat = false;
          }
          {
            "XF86AudioMute" = noctalia "volume-mute";
            "XF86AudioPlay" = noctalia "media toggle";
          };

    # Colors, written by Noctalia whenever the wallpaper changes. Last, so they win.
    extraConfig = ''
      include optional=true "${config.xdg.configHome}/niri/noctalia.kdl"
    '';
  };

  # Discord's "Toggle Mute" (registered through the global shortcuts portal) on F19, saved
  # the way GNOME's settings do it, so Discord doesn't have to ask.
  dconf.settings = with lib.hm.gvariant; {
    "org/gnome/settings-daemon/global-shortcuts".applications = [ "discord" ];
    "org/gnome/settings-daemon/global-shortcuts/discord".shortcuts = [
      (mkTuple [
        "discord-toggle-mute"
        [
          (mkDictionaryEntry [
            "description"
            (mkVariant "Toggle Mute")
          ])
          (mkDictionaryEntry [
            "shortcuts"
            (mkVariant [ "F19" ])
          ])
        ]
      ])
    ];
  };
}
