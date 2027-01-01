{
  config,
  lib,
  pkgs,
  ...
}:
let
  dux = command: {
    spawn = [
      "dms"
      "ipc"
      "call"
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
  config = lib.mkIf (config.my.desktop == "niri") {
    # Adds the niri session to the login screen.
    programs.niri = {
      enable = true;
      # From Chaotic: passing keys through, binding Super on its own and apps' global
      # shortcuts aren't in a release yet (26.04).
      package = pkgs.niri_git;
      useNautilus = false; # KDE's file picker instead, see below
    };

    # KDE's file picker and secrets in oo7; the rest stays as the niri module sets it up
    xdg.portal.config.niri = {
      "org.freedesktop.impl.portal.FileChooser" = lib.mkForce [ "kde" ];
      "org.freedesktop.impl.portal.Secret" = lib.mkForce [ "oo7-portal" ];
    };
    # The niri module turns this on, but secrets are in oo7 (modules/core/secrets.nix)
    services.gnome.gnome-keyring.enable = false;

    # Without these (which Plasma sets itself) KDE apps lose their theme
    # and Dolphin can't find apps for "Open with".
    environment.sessionVariables = {
      QT_QPA_PLATFORMTHEME = "kde";
      XDG_MENU_PREFIX = "plasma-";
    };

    # KDE apps use Breeze cursors unless told otherwise. Same as in gtk.nix
    environment.etc."xdg/kcminputrc".text = ''
      [Mouse]
      cursorTheme=Adwaita
    '';

    # Without this the NVIDIA driver holds on to VRAM niri has freed, up to about 1 GB.
    # The driver already does the same for Hyprland and others, but not for niri:
    # https://niri-wm.github.io/niri/Nvidia.html
    environment.etc."nvidia/nvidia-application-profiles-rc.d/50-niri.json".text = builtins.toJSON {
      rules = [
        {
          pattern = {
            feature = "procname";
            matches = "niri";
          };
          profile = "No VidMem Reuse (niri)";
        }
      ];
      profiles = [
        {
          name = "No VidMem Reuse (niri)";
          settings = [
            {
              key = "GLVidHeapReuseRatio";
              value = 0;
            }
          ];
        }
      ];
    };

    home-manager.users.hoxi = { config, osConfig, ... }: {
      imports = [ ./binds.nix ];

      # Dux (bar, launcher, colors, ...) is in modules/desktop/dux.
      # It writes its own niri config to ~/.config/niri/dms, keybinds included. Only the colors
      # are loaded from there (extraConfig below), so nothing else in its settings changes niri.
      # All options: https://niri-wm.github.io/niri/Configuration:-Introduction.html
      wayland.windowManager.niri = {
        enable = true;
        # The session, its systemd units and portals come from the NixOS module above.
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
            mouse = {
              accel-profile = "flat";
              accel-speed = 0.4;
            };
            touchpad = {
              tap = { };
              dwt = { }; # off while typing
              natural-scroll = { };
              middle-emulation = { };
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
            border.width = 2; # colors come from Dux, see extraConfig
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

          # Lets clicking a notification in Dux focus the app
          debug.honor-xdg-activation-with-invalid-serial = { };

          _children = [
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
                # Rounded, to go with the bar. Clipped, or the apps' own square corners stick out.
                geometry-corner-radius = 12;
                clip-to-geometry = true;
              };
            }
            {
              window-rule = {
                match._props.app-id = "^dev[.]duxlabs[.]shell$";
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

            # Dux asks for blur itself, if it's on in its settings.
            # This blurs the windows behind it, not just the wallpaper.
            {
              layer-rule = {
                match._props.namespace = "^dms:";
                background-effect.xray = false;
              };
            }
            # Blurred wallpaper behind the workspaces in the overview
            {
              layer-rule = {
                match._props.namespace = "^dms:blurwallpaper$";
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
              "Mod+C" = dux "control-center toggle";
              "Mod+Q" = "close-window";
              "Mod+Alt+L" = dux "lock lock";
              "Mod+Escape" = dux "powermenu toggle";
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
              action = dux "launcher toggle";
            };

            # Frees the keyboard from apps that grab every shortcut
            "Mod+Shift+Escape" = {
              repeat = false;
              allow-inhibiting = false;
              action = "toggle-keyboard-shortcuts-inhibit";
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
          # Media keys, through Dux so its popups show
          // withProps { allow-when-locked = true; } {
            "XF86AudioRaiseVolume" = dux "audio increment 5";
            "XF86AudioLowerVolume" = dux "audio decrement 5";
            "XF86AudioNext" = dux "mpris next";
            "XF86AudioPrev" = dux "mpris previous";
            # The space at the end is an empty argument: the current screen
            "XF86MonBrightnessUp" = dux "brightness increment 5 ";
            "XF86MonBrightnessDown" = dux "brightness decrement 5 ";
          }
          //
            withProps
              {
                allow-when-locked = true;
                repeat = false;
              }
              {
                "XF86AudioMute" = dux "audio mute";
                "XF86AudioPlay" = dux "mpris playPause";
              };

        # Colors, written by Dux whenever the wallpaper changes. Last, so they win.
        extraConfig = ''
          include optional=true "${config.xdg.configHome}/niri/dms/colors.kdl"
        '';
      };
    };
  };
}
