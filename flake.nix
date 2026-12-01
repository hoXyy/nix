{
  description = "hoxi's NixOS config";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";

    home-manager = {
      url = "github:nix-community/home-manager/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    plasma-manager = {
      url = "github:nix-community/plasma-manager";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };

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

    axolotl-src = {
      url = "git+https://github.com/mooinglemur/axolotl?ref=main&submodules=1";
      flake = false;
    };

    headset-battery-indicator-src = {
      url = "github:ruflas/headset-battery-indicator/v2.3.2";
      flake = false;
    };

    livesplit-one-gtk = {
      url = "github:hoxyy/livesplit-one-gtk";
      # upstream builds against unstable (its deps need a newer rustc than 26.05 ships)
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      nixpkgs-unstable,
      home-manager,
      nix-vscode-extensions,
      nix-flatpak,
      nix-index-database,
      plasma-manager,
      axolotl-src,
      headset-battery-indicator-src,
      livesplit-one-gtk,
      llm-agents,
      chaotic,
      laminix,
      ...
    }:
    let
      system = "x86_64-linux";
      unstable = import nixpkgs-unstable {
        inherit system;
        config.allowUnfree = true;
      };
      flatpak = nix-flatpak;
    in
    {
      nixosConfigurations.hoxi-nixos = nixpkgs.lib.nixosSystem {
        inherit system;
        specialArgs = {
          inherit
            unstable
            livesplit-one-gtk
            laminix
            ;
        };
        modules = [
          ./configuration.nix
          nix-index-database.nixosModules.default
          chaotic.nixosModules.nyx-cache
          chaotic.nixosModules.nyx-overlay
          chaotic.nixosModules.nyx-registry
          {
            nixpkgs.overlays = [
              nix-vscode-extensions.overlays.default
              # TEMP (2026-11-28): 26.05's deno 2.9.8 -> rusty-v8 150.4.0 isn't on
              # cache.nixos.org and fails to build from source. Give yt-dlp (pulled
              # in by haruna) unstable's cached deno. Remove once stable's is cached.
              (final: prev: { yt-dlp = prev.yt-dlp.override { deno = unstable.deno; }; })
            ];
          }
          home-manager.nixosModules.home-manager
          {
            home-manager = {
              useGlobalPkgs = true;
              useUserPackages = true;
              backupFileExtension = "hm-backup";
              extraSpecialArgs = {
                inherit
                  unstable
                  flatpak
                  axolotl-src
                  headset-battery-indicator-src
                  llm-agents
                  ;
              };
              sharedModules = [ plasma-manager.homeModules.plasma-manager ];
              users.hoxi = import ./home.nix;
            };
          }
        ];
      };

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
          headset-battery-indicator = fromHome "headset-battery-indicator";
          steamos-vapor-theme = fromHome "steamos-vapor-theme";
          livesplit-one-gtk = livesplit-one-gtk.packages.${system}.default;
        };
    };
}
