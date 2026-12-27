{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:
let
  json = pkgs.formats.json { };
  # Named after its contents: Dux only makes new colors when the path changes.
  wallpaperName = "wallpapers/nixos-${
    lib.substring 0 8 (builtins.hashFile "sha256" ./wallpaper.png)
  }.png";
  wallpaper = "${config.xdg.dataHome}/${wallpaperName}";

  # What Dux starts with the first time. After that it's all changed in its settings window.
  # To save the current look here: cp ~/.config/dms/settings.json home/dux-settings.json
  settings = ./dux-settings.json;
  pluginSettings = json.generate "dux-plugin-settings.json" {
    deviceBatteries.enabled = true;
  };
  # Shortcuts apps ask for through the portal. F19 is what the Delete bind in home/niri.nix presses.
  globalShortcuts = json.generate "dux-global-shortcuts.json" {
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
  session = json.generate "dux-session.json" {
    configVersion = 8; # without it Dux takes this for a file from an ancient version
    isLightMode = false;
    wallpaperPath = wallpaper;
  };

  # The plugin runs its helper with whatever python3 is on PATH, which doesn't have pyudev.
  # With it, it updates right away when something's plugged in.
  deviceBatteries =
    inputs.dms-plugin-registry.packages.${pkgs.stdenv.hostPlatform.system}.deviceBatteries.overrideAttrs
      {
        postPatch = ''
          substituteInPlace DeviceBatteriesDaemon.qml --replace-fail \
            '["python3",' '["${lib.getExe (pkgs.python3.withPackages (ps: [ ps.pyudev ]))}",'
        '';
      };
in
{
  imports = [
    inputs.dms.homeModules.dank-material-shell
    inputs.dms-plugin-registry.homeModules.default
  ];

  # All options: https://duxlabs.dev/docs/dms/nixos-flake
  # Leave out `settings` and `session`: they'd make Dux's own settings read-only.
  # The niri part of the flake isn't used either, home/niri.nix has all of that.
  programs.dank-material-shell = {
    enable = true;
    systemd.enable = true;

    # Any plugin from https://plugins.duxlabs.dev can be added by its id, then turned on in
    # Dux's settings. Leave out `settings` here too, same reason.
    plugins.deviceBatteries = {
      enable = true; # headset battery in the bar
      src = lib.mkForce deviceBatteries;
    };
  };

  # Runs when wallpaper.png changes, and replaces whatever was picked in Dux. Otherwise a
  # wallpaper picked in Dux stays.
  xdg.dataFile.${wallpaperName} = {
    source = ./wallpaper.png;
    onChange = ''
      session="${config.xdg.stateHome}/dms/session.json"
      # At boot Dux isn't running yet, so it goes straight into the file
      if reply=$(XDG_RUNTIME_DIR="/run/user/$(id -u)" ${lib.getExe config.programs.dank-material-shell.package} ipc call wallpaper set "${wallpaper}" 2>/dev/null); then
        echo "Dux: $reply"
      elif [ -s "$session" ]; then
        ${lib.getExe pkgs.jq} --arg path "${wallpaper}" '.wallpaperPath = $path' "$session" > "$session.new" \
          && mv "$session.new" "$session"
      fi
    '';
  };

  # Autostarted apps wait until Dux's tray is there. Discord and 1Password only look for one
  # when they start, and have no tray icon if they're faster than Dux.
  xdg.configFile."systemd/user/app-@autostart.service.d/after-dux.conf".text = ''
    [Unit]
    After=dms.service
  '';

  # Only if there's nothing there yet. To start over, delete the four files and switch again.
  home.activation.duxFirstSettings = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    if [ ! -e "${config.xdg.configHome}/dms/settings.json" ]; then
      run install -Dm644 ${settings} "${config.xdg.configHome}/dms/settings.json"
    fi
    if [ ! -e "${config.xdg.configHome}/dms/plugin_settings.json" ]; then
      run install -Dm644 ${pluginSettings} "${config.xdg.configHome}/dms/plugin_settings.json"
    fi
    if [ ! -e "${config.xdg.configHome}/dms/global-shortcuts.json" ]; then
      run install -Dm644 ${globalShortcuts} "${config.xdg.configHome}/dms/global-shortcuts.json"
    fi
    if [ ! -e "${config.xdg.stateHome}/dms/session.json" ]; then
      run install -Dm644 ${session} "${config.xdg.stateHome}/dms/session.json"
    fi
  '';
}
