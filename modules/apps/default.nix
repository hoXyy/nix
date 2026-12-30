{ pkgs, ... }:
{
  imports = [
    ./1password.nix
    ./discord.nix
    ./flatpak.nix
    ./ghostty.nix
    ./helium.nix
    ./obs.nix
  ];

  # Apps with nothing to configure
  home-manager.users.hoxi.home.packages = with pkgs; [
    (callPackage ../../pkgs/axolotl.nix { })
    mpv
    spotify
  ];

  environment.systemPackages = with pkgs; [
    avidemux
    gparted
    imagemagick
  ];

  programs.appimage = {
    enable = true;
    binfmt = true;
  };
}
