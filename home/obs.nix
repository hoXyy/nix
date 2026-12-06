{ pkgs, ... }: {
  programs.obs-studio = {
    enable = true;
    # Force XWayland
    package = pkgs.symlinkJoin {
      name = "obs-studio-xwayland";
      # cudaSupport gives obs-nvenc-test the driver runpath; without it NVENC is reported unsupported.
      paths = [ (pkgs.obs-studio.override { cudaSupport = true; }) ];
      nativeBuildInputs = [ pkgs.makeWrapper ];
      postBuild = ''
        wrapProgram $out/bin/obs --set QT_QPA_PLATFORM xcb
      '';
    };
    plugins = with pkgs.obs-studio-plugins; [
      obs-tuna
      obs-vkcapture
      obs-text-pthread
      obs-pipewire-audio-capture
      obs-source-record
    ];
  };
}
