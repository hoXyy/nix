{ lib, pkgs, ... }:
let
  lua = lib.generators.mkLuaInline;

  # Keybinds. `keys` is a set of "SUPER + Q" = "<Lua dispatcher or function>".
  bind =
    opts: keys:
    lib.mapAttrsToList (key: action: {
      _args = [
        key
        (lua action)
        opts
      ];
    }) keys;

  exec = command: "hl.dsp.exec_cmd(${builtins.toJSON command})";
  noctalia = command: exec "noctalia msg ${command}";

  # SUPER+1..9 switches workspace on the current monitor, SUPER+SHIFT+1..9 moves the window there.
  workspaceBinds = lib.mergeAttrsList (
    map (
      n:
      let
        i = toString n;
      in
      {
        "SUPER + ${i}" = "actions.workspace(${i})";
        "SUPER + SHIFT + ${i}" = "actions.move_to_workspace(${i})";
      }
    ) (lib.range 1 9)
  );
in
{
  # Noctalia (bar, launcher, colors, ...) is in home/noctalia.nix.
  # All options: https://wiki.hypr.land/configuring/
  wayland.windowManager.hyprland = {
    enable = true;
    # Installed by system/hyprland.nix
    package = null;
    portalPackage = null;

    plugins = [ (pkgs.callPackage ../pkgs/hyprland-scroll-overview.nix { }) ];

    systemd = {
      enableXdgAutostart = true;
      variables = [
        "DISPLAY"
        "HYPRLAND_INSTANCE_SIGNATURE"
        "WAYLAND_DISPLAY"
        "XDG_CURRENT_DESKTOP"
        "XDG_SESSION_TYPE"
        "QT_QPA_PLATFORMTHEME"
        "XDG_MENU_PREFIX"
        "NIXOS_OZONE_WL"
      ];
    };

    extraLuaFiles.actions = {
      content = ./hyprland.lua;
      autoLoad = false;
    };

    settings = {
      actions._var = lua ''require("actions")'';

      # Plasma sets these up itself; without them KDE apps lose their theme
      # and Dolphin can't find apps for "Open with".
      env = [
        {
          _args = [
            "QT_QPA_PLATFORMTHEME"
            "kde"
          ];
        }
        {
          _args = [
            "XDG_MENU_PREFIX"
            "plasma-"
          ];
        }
        {
          _args = [
            "NIXOS_OZONE_WL"
            "1"
          ];
        }
      ];

      monitor = [
        {
          output = "HDMI-A-1";
          mode = "3840x2160@120";
          position = "0x0";
          scale = 1.25;
          vrr = 2; # fullscreen only
        }
        {
          output = "eDP-1";
          mode = "1920x1200@165";
          position = "3072x528";
          scale = 1;
        }
      ];

      workspace_rule =
        lib.concatMap
          (
            { monitor, first }:
            map (n: {
              workspace = toString (first + n);
              inherit monitor;
              default_name = toString n;
              default = n == 1;
            }) (lib.range 1 9)
          )
          [
            {
              monitor = "HDMI-A-1";
              first = 0;
            }
            {
              monitor = "eDP-1";
              first = 10;
            }
          ];

      config = {
        general = {
          layout = "scrolling";
          border_size = 2;
          gaps_in = 4; # on each side, so 8 between windows
          # The layout adds gaps_in to the left and right, so this is 16 all around
          gaps_out = {
            top = 16;
            bottom = 16;
            left = 12;
            right = 12;
          };
          no_focus_fallback = true; # stop at the last window instead of wrapping around
        };

        scrolling = {
          column_width = 0.5;
          explicit_column_widths = "0.333, 0.5, 0.667";
          fullscreen_on_one_column = false;
          wrap_focus = false;
          wrap_swapcol = false;
        };

        decoration = {
          rounding = 0;
          blur = {
            size = 3;
            passes = 2;
          };
          shadow = {
            range = 10;
            offset = "2 2";
            color = "rgba(0000007f)";
          };
        };

        input = {
          kb_layout = "pl";
          numlock_by_default = true;
          follow_mouse = 2; # click to focus
        };

        cursor.no_warps = true;

        binds = {
          movefocus_cycles_fullscreen = true;
          window_direction_monitor_fallback = false;
        };

        # X11 apps and games see the real 4K resolution instead of an upscaled 3072x1728.
        xwayland.force_zero_scaling = true;

        group.groupbar = {
          height = 24;
          font_size = 11;
          gradients = true;
          rounding = 0;
          gradient_rounding = 0;
          indicator_height = 0;
        };

        misc = {
          disable_hyprland_logo = true;
          disable_splash_rendering = true;
          focus_on_activate = true;
        };

        ecosystem = {
          no_update_news = true;
          no_donation_nag = true;
        };

        plugin.scrolloverview = {
          scale = 0.5;
          workspace_gap = 60;
          wallpaper = 2; # on the workspaces, and blurred behind them
          blur = true;
          shadow.enabled = true;
        };
      };

      device = {
        name = "razer-razer-deathadder-v3";
        accel_profile = "flat";
        sensitivity = 0.4;
      };

      curve = [
        {
          _args = [
            "move"
            {
              type = "spring";
              mass = 1;
              stiffness = 800;
              dampening = 56.6;
            }
          ];
        }
      ];
      animation = [
        {
          leaf = "windows";
          enabled = true;
          speed = 3;
          spring = "move";
          style = "popin 80%";
        }
        {
          leaf = "workspaces";
          enabled = true;
          speed = 3;
          spring = "move";
          style = "slidevert";
        }
      ];

      bind =
        bind { } (
          workspaceBinds
          // {
            # Apps and session
            "SUPER + Return" = exec "ghostty";
            "SUPER + E" = exec "dolphin";
            "SUPER + C" = noctalia "panel-toggle control-center";
            "SUPER + Q" = "hl.dsp.window.close()";
            "SUPER + ALT + L" = noctalia "session lock";
            "SUPER + Escape" = noctalia "panel-toggle session";
            "Print" = noctalia "screenshot-region";
            "SHIFT + Print" = noctalia "screenshot-fullscreen";

            "SUPER + Tab" = ''actions.overview("toggle all")'';
            "SUPER + mouse_up" = ''actions.focus("left")'';
            "SUPER + mouse_down" = ''actions.focus("right")'';

            # Window size and state
            "SUPER + F" = "actions.maximize(false)"; # keeps the gaps and bar
            "SUPER + SHIFT + F" = ''hl.dsp.window.fullscreen({ mode = "fullscreen" })'';
            "SUPER + M" = "actions.maximize(true)";
            "SUPER + T" = "hl.dsp.window.float()";
            "SUPER + P" = "hl.dsp.window.pin()";
            "SUPER + G" = "actions.toggle_tabbed";

            # Scratchpad
            "SUPER + Space" = ''hl.dsp.workspace.toggle_special("scratchpad")'';
            "SUPER + SHIFT + Space" = "actions.move_to_scratchpad";
            "SUPER + CTRL + Space" = "actions.restore_from_scratchpad";
          }
        )
        # On release, and only if nothing else was pressed
        ++ bind { release = true; } {
          "Super_L" = noctalia "panel-toggle launcher";
        }
        ++ bind { dont_inhibit = true; } {
          "SUPER + SHIFT + Escape" = "actions.toggle_shortcut_grabbing";
        }
        # Mutes the mic in Discord and still deletes. Needs a "Toggle Mute" keybind in Discord,
        # set to any key but Delete. `hyprctl globalshortcuts` lists what apps registered.
        ++
          bind
            {
              non_consuming = true;
              dont_inhibit = true;
            }
            {
              "Delete" = ''hl.dsp.global("discord:discord-toggle-mute")'';
            }
        ++ bind { mouse = true; } {
          "SUPER + mouse:272" = "hl.dsp.window.drag()";
          "SUPER + mouse:273" = "hl.dsp.window.resize()";
        }
        # Repeat while held
        ++ bind { repeating = true; } {
          "ALT + Tab" = noctalia "window-switcher hold";
          "ALT + SHIFT + Tab" = noctalia "window-switcher hold reverse";

          # Focus
          "SUPER + A" = ''actions.focus("left")'';
          "SUPER + D" = ''actions.focus("right")'';
          "SUPER + W" = "actions.focus_or_workspace(-1)";
          "SUPER + S" = "actions.focus_or_workspace(1)";
          "SUPER + Left" = ''actions.focus("left")'';
          "SUPER + Right" = ''actions.focus("right")'';
          "SUPER + Up" = ''actions.focus("up")'';
          "SUPER + Down" = ''actions.focus("down")'';

          # Move windows
          "SUPER + SHIFT + A" = ''hl.dsp.layout("swapcol l")'';
          "SUPER + SHIFT + D" = ''hl.dsp.layout("swapcol r")'';
          "SUPER + SHIFT + W" = "actions.move_or_workspace(-1)";
          "SUPER + SHIFT + S" = "actions.move_or_workspace(1)";
          "SUPER + SHIFT + Left" = ''hl.dsp.layout("swapcol l")'';
          "SUPER + SHIFT + Right" = ''hl.dsp.layout("swapcol r")'';
          "SUPER + SHIFT + Up" = "actions.move(-1)";
          "SUPER + SHIFT + Down" = "actions.move(1)";
          "SUPER + comma" = ''actions.stack("prev")'';
          "SUPER + period" = ''actions.stack("next")'';

          "SUPER + R" = ''hl.dsp.layout("colresize +conf")'';
          "SUPER + minus" = ''hl.dsp.layout("colresize -0.02")'';
          "SUPER + equal" = ''hl.dsp.layout("colresize +0.02")'';
        }
        # Media keys, through Noctalia so its popups show
        ++
          bind
            {
              locked = true;
              repeating = true;
            }
            {
              "XF86AudioRaiseVolume" = noctalia "volume-up";
              "XF86AudioLowerVolume" = noctalia "volume-down";
              "XF86AudioNext" = noctalia "media next";
              "XF86AudioPrev" = noctalia "media previous";
              "XF86MonBrightnessUp" = noctalia "brightness-up";
              "XF86MonBrightnessDown" = noctalia "brightness-down";
            }
        ++ bind { locked = true; } {
          "XF86AudioMute" = noctalia "volume-mute";
          "XF86AudioPlay" = noctalia "media toggle";
        };

      window_rule = [
        {
          name = "noctalia-settings";
          match.class = "^dev[.]noctalia[.]Noctalia$";
          float = true;
          size = "1020 900";
        }
        {
          name = "picture-in-picture";
          match.title = "^(Picture-in-Picture|Picture in picture)$";
          float = true;
          move = "monitor_w-window_w-20 monitor_h-window_h-20";
        }
        {
          # From Hyprland's example config: fixes dragging in some X11 apps
          name = "fix-xwayland-drags";
          match = {
            class = "^$";
            title = "^$";
            xwayland = true;
            float = true;
            fullscreen = false;
            pin = false;
          };
          no_focus = true;
        }
      ];

      layer_rule = [
        {
          name = "noctalia-blur";
          match.namespace = "^noctalia-(bar-.+|dock|panel|attached-panel)$";
          blur = true;
          blur_popups = true;
          ignore_alpha = 0.4;
        }
        {
          # Noctalia animates these itself
          name = "noctalia-no-anim";
          match.namespace = "^noctalia-(bar-.+|notification|dock|panel|attached-panel|osd|window-switcher)$";
          no_anim = true;
        }
      ];
    };

    extraConfig = ''
      hl.on("hyprland.start", function()
        hl.exec_cmd("noctalia")
        -- Games open on the primary screen
        hl.exec_cmd("${lib.getExe pkgs.xrandr} --output HDMI-A-1 --primary")
      end)

      actions.hot_corner()

      -- Colors, written by Noctalia whenever the wallpaper changes
      pcall(function() require("noctalia").apply_theme() end)
    '';
  };
}
