{ inputs, pkgs, ... }:
{
  imports = [
    inputs.chaotic.nixosModules.nyx-cache
    inputs.chaotic.nixosModules.nyx-overlay
    inputs.chaotic.nixosModules.nyx-registry
    inputs.nix-index-database.nixosModules.default
  ];

  nixpkgs.config.allowUnfree = true;

  nix = {
    optimise.automatic = true; # Optimize space by linking identical files in the store

    # Run builds at the lowest CPU and I/O priority so rebuilds don't lag games or the desktop.
    daemonCPUSchedPolicy = "idle";
    daemonIOSchedClass = "idle";

    # Point <nixpkgs> (legacy nix-shell etc.) at the flake's nixpkgs instead of channels.
    nixPath = [ "nixpkgs=${pkgs.path}" ];

    settings = {
      # Enable flakes and the new nix CLI.
      experimental-features = [
        "nix-command"
        "flakes"
      ];

      # Numtide binary cache for llm-agents.nix packages (flake nixConfig isn't applied system-wide).
      extra-substituters = [ "https://cache.numtide.com" ];
      extra-trusted-public-keys = [
        "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
      ];

      warn-dirty = false;

      # Garbage-collect during builds if free space in the store drops below 10 GB.
      min-free = 10 * 1024 * 1024 * 1024;
      download-attempts = 3;

      # Show more of a failed build's log (default 25 lines).
      log-lines = 50;
    };
  };

  # nix-index with a prebuilt weekly database from nix-index-database. Gives
  # `nix-locate`, zsh's "command not found: provided by ..." hint, and
  # `, <command>` to run something without installing it.
  programs.nix-index-database.comma.enable = true;

  home-manager.users.hoxi = {
    programs.nh = {
      enable = true;
      flake = "/home/hoxi/nixos-config/";
      clean = {
        enable = true;
        extraArgs = "--keep 5 --keep-since 7d";
        dates = "daily";
      };
    };

    programs.zsh.shellAliases.nix-rebuild = "nh os switch /home/hoxi/nixos-config";
  };
}
