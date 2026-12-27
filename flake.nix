{
  description = "hoxi's NixOS config";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";

    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Plasma, see the commented-out imports in configuration.nix
    # plasma-manager = {
    #   url = "github:nix-community/plasma-manager";
    #   inputs.nixpkgs.follows = "nixpkgs";
    #   inputs.home-manager.follows = "home-manager";
    # };

    nix-vscode-extensions = {
      url = "github:nix-community/nix-vscode-extensions";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    llm-agents.url = "github:numtide/llm-agents.nix";

    nix-flatpak.url = "github:gmodena/nix-flatpak/?ref=latest";

    chaotic.url = "github:chaotic-cx/nyx/nyxpkgs-unstable";

    laminix = {
      url = "github:jackboykin/laminix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-index-database = {
      url = "github:nix-community/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Dux, the desktop shell. No `follows`: it's built with this config's nixpkgs either way.
    dms.url = "github:duxlabs-dev/dux-shell/stable";

    # Dux's login screen. Unlike the shell it has no `stable` branch, so change this one
    # when the shell moves to 2.3.
    dms-greeter = {
      url = "github:duxlabs-dev/dux-greeter/stable-2.2";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.dux-qt-runtime.follows = "dms/dux-qt-runtime"; # built once for both
    };

    dms-plugin-registry = {
      url = "github:duxlabs-dev/dux-plugin-registry";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    livesplit-one-gtk = {
      url = "github:hoxyy/livesplit-one-gtk";
    };

    helium = {
      url = "github:oxcl/nix-flake-helium-browser";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    inputs@{
      self,
      nixpkgs,
      nixpkgs-unstable,
      home-manager,
      ...
    }:
    let
      system = "x86_64-linux";
      unstable = import nixpkgs-unstable {
        inherit system;
        config.allowUnfree = true;
      };
    in
    {
      nixosConfigurations.hoxi-nixos = nixpkgs.lib.nixosSystem {
        inherit system;
        specialArgs = { inherit inputs unstable; };
        modules = [
          ./configuration.nix
          inputs.nix-index-database.nixosModules.default
          inputs.chaotic.nixosModules.nyx-cache
          inputs.chaotic.nixosModules.nyx-overlay
          inputs.chaotic.nixosModules.nyx-registry
          {
            nixpkgs.overlays = [
              inputs.nix-vscode-extensions.overlays.default
            ];
          }
          home-manager.nixosModules.home-manager
          {
            home-manager = {
              useGlobalPkgs = true;
              useUserPackages = true;
              backupFileExtension = "hm-backup";
              extraSpecialArgs = { inherit inputs unstable; };
              sharedModules = [
                # inputs.plasma-manager.homeModules.plasma-manager
              ];
              users.hoxi = import ./home.nix;
            };
          }
        ];
      };

      formatter.${system} = nixpkgs.legacyPackages.${system}.nixfmt;

      # Used in CI
      checks.${system} =
        let
          cfg = self.nixosConfigurations.hoxi-nixos;
          lib = nixpkgs.lib;
          hmPackages = cfg.config.home-manager.users.hoxi.home.packages;
          fromHome =
            name:
            lib.findFirst (p: lib.getName p == name) (throw "checks: ${name} not in home.packages") hmPackages;
        in
        {
          axolotl = fromHome "axolotl";
          # Patched in home/dux.nix, so an update can break it
          dms-device-batteries =
            cfg.config.home-manager.users.hoxi.programs.dank-material-shell.plugins.deviceBatteries.src;
        };
    };
}
