{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:
let
  plasma = config.my.desktop == "plasma";
  hostFile = "chromium/native-messaging-hosts/org.kde.plasma.browser_integration.json";
in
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
      ]
      ++ lib.optional plasma "cimiefiiaegbelhefglklhhakcgmhkai"; # Plasma Integration
    };
  };

  # Lets the Plasma Integration extension talk to Plasma
  environment.etc = lib.mkIf plasma {
    ${hostFile}.source = "${pkgs.kdePackages.plasma-browser-integration}/etc/${hostFile}";
  };
}
