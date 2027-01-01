{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:
let
  wallpaper = "${./dux/wallpaper.jpg}";
  headset-battery-indicator = pkgs.callPackage ../../pkgs/headset-battery-indicator.nix { };
in
{
  # Only what Plasma itself needs. Apps and services niri uses too are in kde-apps.nix.
  config = lib.mkIf (config.my.desktop == "plasma") {
    services.desktopManager.plasma6.enable = true;

    # Login screen. Only one can be on, so greeter.nix is for niri only.
    services.displayManager.plasma-login-manager.enable = true;
    environment.etc."plasmalogin.conf.d/50-wallpaper.conf".text = ''
      [Greeter]
      WallpaperPluginId=org.kde.image

      [Greeter][Wallpaper][org.kde.image][General]
      Image=file://${wallpaper}
    '';

    # Remove some Plasma stuff I don't need
    programs.kde-pim.enable = false;
    environment.plasma6.excludePackages = with pkgs.kdePackages; [
      discover
      khelpcenter
      krdp
    ];

    # Secrets stay in oo7 (modules/core/secrets.nix), not KWallet. Don't unlock KWallet at
    # login; KWallet itself is turned off in kwalletrc below.
    security.pam.services = {
      login.kwallet.enable = lib.mkForce false;
      kde.kwallet.enable = lib.mkForce false;
    };

    # Plasma's own portal choices, except secrets go to oo7 instead of KWallet
    xdg.portal.config.kde = {
      default = [ "kde" ];
      "org.freedesktop.impl.portal.Settings" = [
        "kde"
        "gtk"
      ];
      "org.freedesktop.impl.portal.Secret" = [ "oo7-portal" ];
      "org.freedesktop.impl.portal.Notification" = [ "plasmanotify" ];
    };

    home-manager.users.hoxi = {
      imports = [ inputs.plasma-manager.homeModules.plasma-manager ];

      # Headset battery in the tray, which Plasma's battery widget doesn't show.
      # Dux has its own (the deviceBatteries plugin).
      home.packages = [ headset-battery-indicator ];
      xdg.autostart.entries = [
        "${headset-battery-indicator}/share/applications/headset-battery-indicator.desktop"
      ];

      # GTK apps get their theme, cursor and fonts from Plasma itself, which syncs them over.
      programs.plasma = {
        enable = true;

        session.sessionRestore.restoreOpenApplicationsOnLogin = "startWithEmptySession";

        kscreenlocker.appearance.wallpaper = wallpaper;

        workspace = {
          lookAndFeel = "org.kde.breezedark.desktop";
          colorScheme = "BreezeDark";
          cursor = {
            theme = "breeze_cursors";
            size = 24;
          };
          inherit wallpaper;
        };
        # Normally only runs when the theme here changes. But other desktops write to the same
        # files, so set it on every login.
        startup.startupScript.apply_themes.runAlways = true;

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

        # Secrets are kept by oo7. Turn KWallet off so it doesn't take over the
        # Secret Service API from it.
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
    };
  };
}
