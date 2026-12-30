{ inputs, unstable, ... }:
{
  # Home Manager is part of the NixOS config. There's no separate home.nix: each module
  # sets what it needs in `home-manager.users.hoxi`, next to its system settings.
  # If that's a function, its `config` and `lib` are Home Manager's, and the
  # system's config is `osConfig`.
  imports = [ inputs.home-manager.nixosModules.home-manager ];

  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    backupFileExtension = "hm-backup";
    extraSpecialArgs = { inherit inputs unstable; };

    users.hoxi = {
      programs.home-manager.enable = true;
      home.username = "hoxi";
      home.homeDirectory = "/home/hoxi";
    };
  };
}
