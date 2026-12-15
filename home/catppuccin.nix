{ pkgs, ... }:
let
  flavor = "mocha";
  accent = "mauve";

  konsole-theme = pkgs.fetchFromGitHub {
    owner = "catppuccin";
    repo = "konsole";
    rev = "a4e18c1c8bba6c283ed3b539100050c3d9a80bee";
    hash = "sha256-TR6eivKpBBzRJCZgFu6YdHtvfGMxl7m7+Ff5T7rcSPg=";
  };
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

  # Konsole color scheme, used by the profile in home/plasma.nix
  xdg.dataFile."konsole/catppuccin-${flavor}.colorscheme".source =
    "${konsole-theme}/themes/catppuccin-${flavor}.colorscheme";
}
