{ unstable, ... }: {
  programs.obs-studio = {
    enable = true;
    package = unstable.obs-studio;
    plugins = [
      unstable.obs-studio-plugins.obs-tuna
      unstable.obs-studio-plugins.obs-vkcapture
      unstable.obs-studio-plugins.obs-text-pthread
      unstable.obs-studio-plugins.obs-pipewire-audio-capture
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
