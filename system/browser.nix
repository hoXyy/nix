{
  lib,
  pkgs,
  inputs,
  ...
}:

{
  imports = [ inputs.helium.nixosModules.default ];

  programs.helium = {
    enable = true;

    policies = {
      DefaultBrowserSettingEnabled = false;
      MetricsReportingEnabled = false;

      # 1Password handles passwords
      PasswordManagerEnabled = false;

      SiteSearchSettings = [
        {
          name = "Nix Packages";
          shortcut = "np";
          url = "https://search.nixos.org/packages?channel=26.11&query={searchTerms}";
        }
        {
          name = "MyNixOS";
          shortcut = "nix";
          url = "https://mynixos.com/search?q={searchTerms}";
        }
      ];

      ExtensionInstallForcelist = [
        "aeblfdkhhhdcdjpifhhbdiojplfjncoa" # 1Password
        "mnjggcdmjocbbbhaepdhchncahnbgone" # SponsorBlock
        "fadndhdgpmmaapbmfcknlfgcflmmmieb" # FrankerFaceZ
        "kdbmhfkmnlmbkgbabkdealhhbfhlmmon" # SteamDB
        "cimiefiiaegbelhefglklhhakcgmhkai" # Plasma Integration
      ];
    };
  };

  environment.etc."chromium/native-messaging-hosts/org.kde.plasma.browser_integration.json".source =
    "${pkgs.kdePackages.plasma-browser-integration}/etc/chromium/native-messaging-hosts/org.kde.plasma.browser_integration.json";

  home-manager.users.hoxi.xdg.mimeApps = {
    enable = true;
    defaultApplications =
      lib.genAttrs [
        "text/html"
        "application/xhtml+xml"
        "x-scheme-handler/http"
        "x-scheme-handler/https"
        "x-scheme-handler/about"
        "x-scheme-handler/unknown"
      ] (_: "helium.desktop")
      // {
        "x-scheme-handler/bruno" = "bruno.desktop";
        "x-scheme-handler/claude-cli" = "claude-code-url-handler.desktop";
        "x-scheme-handler/t3code" = "com.t3tools.T3Code.desktop";
      };
  };
}
