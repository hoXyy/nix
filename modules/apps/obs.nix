{
  config,
  lib,
  pkgs,
  ...
}:
let
  plasma = config.my.desktop == "plasma";
  # cudaSupport gives obs-nvenc-test the driver runpath; without it NVENC is reported unsupported.
  obs = pkgs.obs-studio.override { cudaSupport = true; };
  # Forces XWayland, so global hotkeys see keys without taking them from other apps
  # (XwaylandEavesdrops below)
  obsXwayland = pkgs.symlinkJoin {
    name = "obs-studio-xwayland";
    paths = [ obs ];
    nativeBuildInputs = [ pkgs.makeWrapper ];
    postBuild = ''
      wrapProgram $out/bin/obs --set QT_QPA_PLATFORM xcb
    '';
  };
in
{
  home-manager.users.hoxi = lib.mkMerge [
    {
      programs.obs-studio = {
        enable = true;
        package = if plasma then obsXwayland else obs;
        plugins =
          with pkgs.obs-studio-plugins;
          [
            obs-tuna
            obs-vkcapture
            obs-text-pthread
            obs-pipewire-audio-capture
            obs-source-record
          ]
          # Hotkeys through the global shortcuts portal, for OBS on Wayland (niri)
          ++ lib.optional (!plasma) obs-wayland-hotkeys;
      };
    }
    (lib.mkIf plasma {
      # Let XWayland apps see keys for global hotkeys
      programs.plasma.configFile.kwinrc.Xwayland.XwaylandEavesdrops = "All";
    })
  ];
}
