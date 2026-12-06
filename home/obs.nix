{ unstable, ... }: {
  programs.obs-studio = {
    enable = true;
    package = unstable.obs-studio;
    plugins = with unstable; [
      obs-studio-plugins.obs-tuna
      obs-studio-plugins.obs-vkcapture
      obs-studio-plugins.obs-text-pthread
      obs-studio-plugins.obs-pipewire-audio-capture
      obs-studio-plugins.obs-source-record
    ];
  };

  # Custom desktop entry for XWayland
  xdg.desktopEntries."com.obsproject.Studio" = {
    name = "OBS Studio";
    genericName = "Streaming/Recording Software";
    exec = "env QT_QPA_PLATFORM=xcb obs";
    icon = "com.obsproject.Studio";
    categories = [
      "AudioVideo"
      "Recorder"
    ];
    settings.StartupWMClass = "obs";
  };
}
