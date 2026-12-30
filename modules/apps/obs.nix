{ pkgs, ... }: {
  home-manager.users.hoxi = {
    programs.obs-studio = {
      enable = true;
      # cudaSupport gives obs-nvenc-test the driver runpath; without it NVENC is reported unsupported.
      package = pkgs.obs-studio.override { cudaSupport = true; };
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
  };
}
