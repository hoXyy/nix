{ pkgs, ... }: {
  programs.obs-studio = {
    enable = true;
    # Force XWayland in Plasma, where global hotkeys rely on XwaylandEavesdrops (home/plasma.nix).
    # In Hyprland it runs on Wayland and gets hotkeys through obs-wayland-hotkeys.
    package = pkgs.symlinkJoin {
      name = "obs-studio-xwayland";
      # cudaSupport gives obs-nvenc-test the driver runpath; without it NVENC is reported unsupported.
      paths = [ (pkgs.obs-studio.override { cudaSupport = true; }) ];
      nativeBuildInputs = [ pkgs.makeWrapper ];
      postBuild = ''
        wrapProgram $out/bin/obs \
          --run 'if [ "$XDG_CURRENT_DESKTOP" = KDE ]; then export QT_QPA_PLATFORM=xcb; fi'
      '';
    };
    plugins = with pkgs.obs-studio-plugins; [
      obs-tuna
      obs-vkcapture
      obs-text-pthread
      obs-pipewire-audio-capture
      obs-source-record
      obs-wayland-hotkeys
    ];
  };
}
