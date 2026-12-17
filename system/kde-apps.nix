{ lib, pkgs, ... }:
{
  # KDE apps and services used outside Plasma too. Plasma pulls most of this in
  # itself, so listing it here only matters once system/plasma.nix is off.
  environment.systemPackages = with pkgs.kdePackages; [
    dolphin
    dolphin-plugins
    ark # archives, also from Dolphin's right-click menu
    gwenview # images
    okular # PDFs

    # Network shares, phones, editing files as admin
    kio
    kio-extras
    kio-fuse
    kio-admin

    # Thumbnails and image formats
    kdegraphics-thumbnailers
    ffmpegthumbs
    kimageformats
    qtimageformats

    # Looks: Breeze, and the Qt theme plugin that reads KDE's colors
    plasma-integration
    breeze
    breeze-icons
    qqc2-desktop-style
    qtsvg
    qtwayland

    # "Open with" and file associations
    kservice
    kde-cli-tools
    pkgs.shared-mime-info
  ];

  # Dolphin builds its "Open with" list from this menu, which belongs to Plasma.
  # Copied, so it doesn't pull in the rest of Plasma.
  environment.etc."xdg/menus/plasma-applications.menu".source =
    pkgs.runCommand "plasma-applications.menu" { }
      "cp ${pkgs.kdePackages.plasma-workspace}/etc/xdg/menus/plasma-applications.menu $out";

  # Dolphin's "Open Terminal Here", and the font in KDE apps
  environment.etc."xdg/kdeglobals".text = ''
    [General]
    TerminalApplication=ghostty
    TerminalService=com.mitchellh.ghostty.desktop
    font=Adwaita Sans,10,-1,5,400,0,0,0,0,0,0,0,0,0,0,1
    menuFont=Adwaita Sans,10,-1,5,400,0,0,0,0,0,0,0,0,0,0,1
    toolBarFont=Adwaita Sans,10,-1,5,400,0,0,0,0,0,0,0,0,0,0,1
    smallestReadableFont=Adwaita Sans,8,-1,5,400,0,0,0,0,0,0,0,0,0,0,1
  '';

  # KDE's file picker in Umbriel; the rest stays as Umbriel sets it up.
  xdg.portal = {
    extraPortals = [ pkgs.kdePackages.xdg-desktop-portal-kde ];
    config.umbriel = {
      default = [
        "umbriel"
        "gtk"
      ];
      "org.freedesktop.impl.portal.FileChooser" = [ "kde" ];
    };
  };

  # Drives and USB sticks in Dolphin
  services.udisks2.enable = true;

  # Battery and power profiles, used by Noctalia
  services.upower.enable = true;
  services.power-profiles-daemon.enable = true;

  # Let KDE apps find each other's data files
  environment.pathsToLink = [ "/share" ];

  # Password prompts for GPG and SSH
  programs.gnupg.agent.pinentryPackage = pkgs.pinentry-qt;
  programs.ssh.askPassword = "${pkgs.kdePackages.ksshaskpass.out}/bin/ksshaskpass";

  # Default fonts. Noto covers scripts Adwaita Sans lacks
  fonts = {
    packages = with pkgs; [
      adwaita-fonts
      noto-fonts
      hack-font
    ];
    fontconfig.defaultFonts = {
      monospace = lib.mkDefault [
        "Hack"
        "Noto Sans Mono"
      ];
      sansSerif = [
        "Adwaita Sans"
        "Noto Sans"
      ];
      serif = lib.mkDefault [ "Noto Serif" ];
    };
  };
}
