{ pkgs, ... }:
let
  flavor = "mocha";
  accent = "mauve";
in
{
  # catppuccin/nix: themes every supported program that's enabled (VS Code, Zed, OBS, delta, zsh, ...)
  catppuccin = {
    enable = true;
    autoEnable = true;
    inherit flavor accent;
  };

  # Plasma itself isn't covered by catppuccin/nix; color scheme comes from nixpkgs.
  # Selected in home/plasma.nix.
  home.packages = [
    (pkgs.catppuccin-kde.override {
      flavour = [ flavor ];
      accents = [ accent ];
    })
  ];
}
