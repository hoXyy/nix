{
  imports = [
    # This machine's hardware
    ./hardware-configuration.nix
    ./asus.nix
    ./kernel.nix
    ./nvidia.nix
    ./storage.nix

    ../../modules/core
    ../../modules/desktop
    ../../modules/apps
    ../../modules/dev
    ../../modules/gaming
  ];

  networking.hostName = "hoxi-nixos";

  # The releases this was first installed with, for compatibility with existing data.
  # Not the current version: don't change these when upgrading.
  system.stateVersion = "26.05";
  home-manager.users.hoxi.home.stateVersion = "26.05";
}
