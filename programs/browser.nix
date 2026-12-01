let
  # Force-install an extension from addons.mozilla.org; Firefox keeps it updated.
  amo = slug: {
    install_url = "https://addons.mozilla.org/firefox/downloads/latest/${slug}/latest.xpi";
    installation_mode = "force_installed";
  };
  # Same, but also allowed to run in private windows.
  amoPrivate = slug: amo slug // { private_browsing = true; };
in
{
  programs.firefox = {
    enable = true;

    policies = {
      DisableTelemetry = true;
      DisableFirefoxStudies = true;
      DisablePocket = true;
      DontCheckDefaultBrowser = true;

      FirefoxHome = {
        SponsoredTopSites = false;
        SponsoredPocket = false;
        Pocket = false;
      };

      FirefoxSuggest = {
        SponsoredSuggestions = false;
        ImproveSuggest = false;
      };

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
          URLTemplate = "https://search.nixos.org/packages?channel=26.05&query={searchTerms}";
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
        "ATBC@EasonWong" = amo "adaptive-tab-bar-colour";
        "frankerfacez@frankerfacez.com" = amo "frankerfacez";
        "firefox-extension@steamdb.info" = amo "steam-database";
        "plasma-browser-integration@kde.org" = amoPrivate "plasma-integration";
      };
    };

    preferences = {
      "privacy.globalprivacycontrol.enabled" = true;
      "browser.aboutConfig.showWarning" = false;
    };
  };
}
