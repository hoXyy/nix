{ pkgs, ... }: {
  programs.obs-studio = {
    enable = true;
    # cudaSupport gives obs-nvenc-test the driver runpath; without it NVENC is reported unsupported.
    package = pkgs.obs-studio.override { cudaSupport = true; };
    # Plasma: use this instead of the line above and obs-wayland-hotkeys below. It forces
    # XWayland, so global hotkeys see keys without taking them from other apps
    # (XwaylandEavesdrops in home/plasma.nix).
    # package = pkgs.symlinkJoin {
    #   name = "obs-studio-xwayland";
    #   paths = [ (pkgs.obs-studio.override { cudaSupport = true; }) ];
    #   nativeBuildInputs = [ pkgs.makeWrapper ];
    #   postBuild = ''
    #     wrapProgram $out/bin/obs --set QT_QPA_PLATFORM xcb
    #   '';
    # };
    plugins = with pkgs.obs-studio-plugins; [
      obs-tuna
      obs-vkcapture
      obs-text-pthread
      obs-pipewire-audio-capture
      obs-source-record
      # Hotkeys through the global shortcuts portal, for OBS on Wayland (niri)
      obs-wayland-hotkeys
    ];
  };
}
