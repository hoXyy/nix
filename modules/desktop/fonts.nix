{
  config,
  lib,
  pkgs,
  ...
}:
{
  fonts = {
    enableDefaultPackages = true;
    packages = with pkgs; [
      adwaita-fonts
      noto-fonts
      hack-font
      nerd-fonts.jetbrains-mono
      (callPackage ../../pkgs/google-sans-flex.nix { }) # Dux's interface font

      # Microsoft's fonts, and replacements with the same metrics
      vista-fonts
      corefonts
      carlito
      caladea
    ];
    fontDir.enable = true;

    fontconfig = {
      useEmbeddedBitmaps = true;
      # Noto covers scripts Adwaita Sans lacks
      defaultFonts = {
        monospace = lib.mkDefault [
          "Hack"
          "Noto Sans Mono"
        ];
        # Plasma sets Noto Sans itself
        sansSerif = lib.mkIf (config.my.desktop == "niri") [
          "Adwaita Sans"
          "Noto Sans"
        ];
        serif = lib.mkDefault [ "Noto Serif" ];
      };
    };
  };
}
