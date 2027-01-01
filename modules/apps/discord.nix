{
  config,
  lib,
  pkgs,
  unstable,
  ...
}:
let
  desktop = config.my.desktop;

  # Shortcuts apps ask for through the portal, which Dux keeps in this file.
  # F19 is what the Delete binds below press.
  globalShortcuts = (pkgs.formats.json { }).generate "dux-global-shortcuts.json" {
    apps = [
      {
        id = "discord";
        shortcuts = [
          {
            id = "discord-toggle-mute";
            description = "Toggle Mute";
            triggers = [ "F19" ];
          }
        ];
      }
    ];
  };
in
{
  # Fakes key presses for the mute bind below.
  # Anything in the ydotool group can do that.
  programs.ydotool.enable = true;
  users.users.hoxi.extraGroups = [ config.programs.ydotool.group ];

  # Plasma's version of the mute bind in niri below. Plasma's shortcuts always swallow the key,
  # so triggerhappy watches the keyboard instead (without grabbing it) and taps F19. KWin takes
  # that as Discord's shortcut, so no app sees it.
  # Not KDE's D-Bus `invokeShortcut`: it only sends the press, and Discord waits for the release.
  services.triggerhappy = lib.mkIf (desktop == "plasma") {
    enable = true;
    user = "hoxi"; # in the ydotool group, see above
    bindings = [
      {
        keys = [ "DELETE" ];
        event = "press";
        # 189 is KEY_F19: press, release
        cmd = "env YDOTOOL_SOCKET=${config.environment.variables.YDOTOOL_SOCKET} ${lib.getExe pkgs.ydotool} key 189:1 189:0";
      }
    ];
  };

  home-manager.users.hoxi = lib.mkMerge [
    {
      home.packages = [ unstable.discord ];
      xdg.autostart.entries = [ "${unstable.discord}/share/applications/discord.desktop" ];
    }
    (lib.mkIf (desktop == "plasma") {
      programs.plasma.shortcuts.discord.discord-toggle-mute = "F19";
    })
    (lib.mkIf (desktop == "niri") (
      { config, lib, ... }:
      {
        # Mutes the mic in Discord and still deletes. niri can't trigger an app's global
        # shortcut from a bind, and swallows the key if the app gets it directly. So this
        # taps F19, which is Discord's "Toggle Mute" shortcut (above).
        # F19 because the default keymap turns F13-F18 and F20-F24 into other keys.
        wayland.windowManager.niri.binds."Delete" = {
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

        # Only if there's nothing there yet, like Dux's other settings (modules/desktop/dux)
        home.activation.discordMuteShortcut = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
          if [ ! -e "${config.xdg.configHome}/dms/global-shortcuts.json" ]; then
            run install -Dm644 ${globalShortcuts} "${config.xdg.configHome}/dms/global-shortcuts.json"
          fi
        '';
      }
    ))
  ];
}
