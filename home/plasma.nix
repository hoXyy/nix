{ config, pkgs, ... }: {
  # GTK apps in Breeze Dark too. Owning gtk.css also replaces the one Noctalia wrote.
  gtk = {
    theme = {
      package = pkgs.kdePackages.breeze-gtk;
      name = "Breeze-Dark";
    };
    gtk3.extraCss = "/* Colors come from the Breeze-Dark theme */";
    gtk4.extraCss = "/* Colors come from the Breeze-Dark theme */";
    # Plasma rewrites ~/.gtkrc-2.0 when its look changes, which blocks Home Manager from
    # switching. The gtkconfig module doing it is turned off below; this is in case it runs anyway.
    gtk2.force = true;
  };

  programs.plasma = {
    enable = true;

    # Home Manager sets the GTK theme, cursor and fonts (above and in home.nix),
    # so Plasma shouldn't write its own copies of those files
    configFile.kded5rc.Module-gtkconfig.autoload = false;

    session.sessionRestore.restoreOpenApplicationsOnLogin = "startWithEmptySession";

    kscreenlocker.appearance.wallpaper = config.programs.plasma.workspace.wallpaper;

    workspace = {
      lookAndFeel = "org.kde.breezedark.desktop";
      colorScheme = "BreezeDark";
      # Same cursor as home.pointerCursor in home.nix
      cursor = {
        theme = "breeze_cursors";
        size = 24;
      };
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
                "applications:com.mitchellh.ghostty.desktop"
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

    # Discord's "Toggle Mute" (registered through the global shortcuts portal) on F19,
    # which Delete presses through ydotool (system/plasma.nix)
    shortcuts.discord.discord-toggle-mute = "F19";

    # Let XWayland apps (e.g. OBS in X11 mode) see keys for global hotkeys
    configFile.kwinrc.Xwayland.XwaylandEavesdrops = "All";

    # Secrets are kept by oo7 (system/secrets.nix). Turn KWallet off so it doesn't
    # take over the Secret Service API from it.
    configFile.kwalletrc = {
      Wallet.Enabled = false;
      "org.freedesktop.secrets".apiEnabled = false;
    };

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
}
