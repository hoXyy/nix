{ config, ... }: {
  programs.plasma = {
    enable = true;

    session.sessionRestore.restoreOpenApplicationsOnLogin = "startWithEmptySession";

    kscreenlocker.appearance.wallpaper = config.programs.plasma.workspace.wallpaper;

    workspace = {
      lookAndFeel = "com.valve.vapor.desktop";
      wallpaper = "${./wallpaper.png}";
    };

    panels = [
      {
        screen = "all";
        location = "bottom";
        height = 46;
        floating = false;
        widgets = [
          {
            kickoff.icon = "nix-snowflake-white";
          }
          {
            iconTasks = {
              behavior.grouping.clickAction = "showTooltips";
              appearance = {
                showTooltips = true;
                highlightWindows = true;
              };
              launchers = [
                "preferred://browser"
                "preferred://filemanager"
                "applications:discord.desktop"
                "applications:org.kde.konsole.desktop"
                "applications:code.desktop"
                "applications:dev.zed.Zed.desktop"
                "applications:com.obsproject.Studio.desktop"
                "applications:org.livesplit.LiveSplitOne.desktop"
                "applications:steam.desktop"
                "applications:com.fastmail.Fastmail.desktop"
                "applications:spotify.desktop"
              ];
            };
          }
          "org.kde.plasma.marginsseparator"
          "org.kde.plasma.systemtray"
          "org.kde.plasma.digitalclock"
          "org.kde.plasma.showdesktop"
        ];
      }
    ];

    kwin = {
      edgeBarrier = 0;
      cornerBarrier = false;
      effects.shakeCursor.enable = false;
    };

    # Let XWayland apps (e.g. OBS in X11 mode) see keys for global hotkeys
    configFile.kwinrc.Xwayland.XwaylandEavesdrops = "All";

    input.mice = [
      {
        name = "Razer Razer DeathAdder V3";
        vendorId = "1532";
        productId = "00b2";
        accelerationProfile = "none";
        acceleration = 0.4;
      }
    ];
  };

  programs.konsole = {
    enable = true;
    defaultProfile = "Vapor";

    profiles.Vapor = {
      # Explicit, so a Konsole that inherited Steam's environment (SHELL=/bin/bash),
      # e.g. opened from a "Browse local files" Dolphin, still starts zsh.
      command = "/run/current-system/sw/bin/zsh";
      colorScheme = "Vapor";
      font = {
        name = "JetBrainsMono Nerd Font";
        size = 11;
      };
    };
  };
}
