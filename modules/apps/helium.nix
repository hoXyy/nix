{ inputs, ... }:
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
      ];
    };
  };
}
