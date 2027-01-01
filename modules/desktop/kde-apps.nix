{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:
{
  imports = [ inputs.laminix.nixosModules.default ];

  # KDE apps and the services they need, for every desktop
  environment.systemPackages = with pkgs.kdePackages; [
    dolphin
    dolphin-plugins
    ark # archives, also from Dolphin's right-click menu
    gwenview # images
    okular # PDFs
    kalk # calculator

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

  # Dolphin's "Open Terminal Here", and the look of KDE apps under niri
  environment.etc."xdg/kdeglobals".text = ''
    [General]
    TerminalApplication=ghostty
    TerminalService=com.mitchellh.ghostty.desktop
  ''
  # Plasma has its own fonts (Noto Sans) and colors. The fonts still belong to [General].
  + lib.optionalString (config.my.desktop == "niri") ''
    font=Adwaita Sans,10,-1,5,400,0,0,0,0,0,0,0,0,0,0,1
    menuFont=Adwaita Sans,10,-1,5,400,0,0,0,0,0,0,0,0,0,0,1
    toolBarFont=Adwaita Sans,10,-1,5,400,0,0,0,0,0,0,0,0,0,0,1
    smallestReadableFont=Adwaita Sans,8,-1,5,400,0,0,0,0,0,0,0,0,0,0,1

    # Written by Dux from the wallpaper's colors
    [UiSettings]
    ColorScheme=DankMatugen
  '';

  # KDE's file picker. Plasma picks it itself; for niri, modules/desktop/niri does
  xdg.portal.extraPortals = [ pkgs.kdePackages.xdg-desktop-portal-kde ];

  # Drives and USB sticks in Dolphin
  services.udisks2.enable = true;

  # Battery and power profiles, used by Dux and Plasma
  services.upower.enable = true;
  services.power-profiles-daemon.enable = true;

  # Let KDE apps find each other's data files
  environment.pathsToLink = [ "/share" ];

  # Password prompts for GPG and SSH
  programs.gnupg.agent.pinentryPackage = pkgs.pinentry-qt;
  programs.ssh.askPassword = "${pkgs.kdePackages.ksshaskpass.out}/bin/ksshaskpass";

  # Enable Laminix for better KDE performance
  environment.laminix.enable = true;

  home-manager.users.hoxi.home.packages = with pkgs.kdePackages; [
    kate
    filelight
  ];
}
