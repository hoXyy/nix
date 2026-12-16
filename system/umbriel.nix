{ inputs, ... }:
{
  imports = [ inputs.umbriel.nixosModules.default ];

  # Adds the Umbriel session to the login screen.
  # Settings and keybinds are in home/umbriel.nix.
  programs.umbriel.enable = true;

  # Binary cache for Umbriel, its portal and Noctalia.
  nix.settings = {
    extra-substituters = [ "https://noctalia.cachix.org" ];
    extra-trusted-public-keys = [
      "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
    ];
  };
}
