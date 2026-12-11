{ lib, pkgs, inputs, ... }:

let
  # Force-install an extension from addons.mozilla.org; Zen keeps it updated.
  amo = slug: {
    install_url = "https://addons.mozilla.org/firefox/downloads/latest/${slug}/latest.xpi";
    installation_mode = "force_installed";
  };
  # Same, but also allowed to run in private windows.
  amoPrivate = slug: amo slug // { private_browsing = true; };
in
{
  imports = [ inputs.zen-browser.homeModules.beta ];

  # Pin Zen as the default browser. Home Manager makes ~/.config/mimeapps.list
  # read-only, so other browsers (or KDE) can't quietly take over; any other
  # handler you want has to be listed here too.
  xdg.mimeApps = {
    enable = true;
    defaultApplications =
      lib.genAttrs [
        "text/html"
        "application/xhtml+xml"
        "x-scheme-handler/http"
        "x-scheme-handler/https"
        "x-scheme-handler/about"
        "x-scheme-handler/unknown"
      ] (_: "zen-beta.desktop")
      // {
        "x-scheme-handler/bruno" = "bruno.desktop";
        "x-scheme-handler/claude-cli" = "claude-code-url-handler.desktop";
        "x-scheme-handler/t3code" = "com.t3tools.T3Code.desktop";
      };
  };

  programs.zen-browser = {
    enable = true;

    # Reference: https://mozilla.github.io/policy-templates/
    policies = {
      DisableTelemetry = true;
      DisableFirefoxStudies = true;
      DisablePocket = true;
      DontCheckDefaultBrowser = true;

      UserMessaging = {
        ExtensionRecommendations = false;
        FeatureRecommendations = false;
        MoreFromMozilla = false;
        SkipOnboarding = true;
      };

      DisableFirefoxAccounts = true;

      AIControls.Default = {
        Value = "blocked";
        Locked = true;
      };

      AIControls.Translations = {
        Value = "available";
        Locked = false;
      };

      # 1Password handles passwords
      PasswordManagerEnabled = false;
      OfferToSaveLogins = false;

      SearchEngines.Default = "DuckDuckGo";
      SearchEngines.Add = [
        {
          Name = "Nix Packages";
          URLTemplate = "https://search.nixos.org/packages?channel=26.11&query={searchTerms}";
          IconURL = "https://nixos.org/favicon.ico";
          Alias = "@np";
        }
        {
          Name = "MyNixOS";
          URLTemplate = "https://mynixos.com/search?q={searchTerms}";
          IconURL = "https://mynixos.com/favicon.ico";
          Alias = "@nix";
        }
      ];

      ExtensionSettings = {
        "uBlock0@raymondhill.net" = amoPrivate "ublock-origin";
        "{d634138d-c276-4fc8-924b-40a0ea21d284}" = amoPrivate "1password-x-password-manager";
        "sponsorBlocker@ajay.app" = amo "sponsorblock";
        "frankerfacez@frankerfacez.com" = amo "frankerfacez";
        "firefox-extension@steamdb.info" = amo "steam-database";
        "plasma-browser-integration@kde.org" = amoPrivate "plasma-integration";
        "firefoxpwa@filips.si" = amo "pwas-for-firefox";
      };

      Preferences = {
        "privacy.globalprivacycontrol.enabled" = true;
        "browser.aboutConfig.showWarning" = false;

        # Always start fresh: Zen defaults to restoring the last session (3),
        # and don't offer to restore after a crash either.
        "browser.startup.page" = 1;
        "browser.sessionstore.resume_from_crash" = false;

        # Unload background tabs (idle 10+ min) when the system runs low on
        # memory. Already the default on Windows/macOS, off on Linux.
        "browser.tabs.unloadOnLowMemory" = true;
        # Pages kept fully in memory for instant back/forward. The default
        # (-1) scales with RAM, so 8 here; 2 still covers the usual back-and-forth.
        "browser.sessionhistory.max_total_viewers" = 2;

        "zen.urlbar.behavior" = "float";
        "zen.welcome-screen.seen" = true;
      };
    };

    nativeMessagingHosts = [
      pkgs.kdePackages.plasma-browser-integration
      pkgs.firefoxpwa
    ];

    profiles.default = {
      # Adopt the profile Zen created on first launch instead of making a new one.
      name = "Default Profile";
      path = "4e40cktn.Default Profile";

      # Applied on switch while Zen is closed.
      extensionButtons."zen-sidebar-top-buttons" = [
        "uBlock0@raymondhill.net"
        "{d634138d-c276-4fc8-924b-40a0ea21d284}"
      ];

      sine = {
        enable = true;
        mods = [
          "floating-statusbar"
        ];
      };
    };
  };
}
