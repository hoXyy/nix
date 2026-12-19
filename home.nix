{
  config,
  osConfig,
  lib,
  pkgs,
  unstable,
  ...
}:

let
  headset-battery-indicator = pkgs.callPackage ./pkgs/headset-battery-indicator.nix { };

  buttonLayout = "appmenu:close";
in
{
  programs.home-manager.enable = true;
  home.username = "hoxi";
  home.homeDirectory = "/home/hoxi";
  home.file.".face.icon".source = ./home/avatar.jpg;

  imports = [
    ./home/zsh.nix
    ./home/git.nix
    ./home/obs.nix
    ./home/dev.nix
    ./home/vscode.nix
    ./home/zed.nix
    ./home/flatpak.nix
    ./home/plasma.nix
    ./home/ghostty.nix
    # Hyprland + Noctalia, see configuration.nix
    #./home/noctalia.nix
    #./home/hyprland.nix
  ];

  home.packages = with pkgs; [
    mpv
    spotify
    nixfmt
    nil
    (pkgs.callPackage ./pkgs/axolotl.nix { })
    headset-battery-indicator
    unstable.discord
    android-tools
    kdePackages.kate
    kdePackages.filelight
  ];

  # Set up NH
  programs.nh = {
    enable = true;
    flake = "/home/hoxi/nixos-config/";
    clean = {
      enable = true;
      extraArgs = "--keep 5 --keep-since 7d";
      dates = "daily";
    };
  };

  # XDG Autostart
  xdg.autostart = {
    enable = true;
    entries = [
      "${unstable.discord}/share/applications/discord.desktop"
      "${headset-battery-indicator}/share/applications/headset-battery-indicator.desktop"
      "${unstable.steam}/share/applications/steam.desktop"
    ];
  };

  # 1Password: own entry so it starts in the tray and doesn't depend on the
  # package's .desktop filename. Uses the NixOS module's (wrapped) package.
  xdg.configFile."autostart/1password.desktop".text = ''
    [Desktop Entry]
    Type=Application
    Name=1Password
    Exec=${lib.getExe osConfig.programs._1password-gui.package} --silent
    Icon=1password
    X-GNOME-Autostart-enabled=true
  '';

  # Cursor for GTK apps and everything that reads the default theme
  home.pointerCursor = {
    enable = true;
    package = pkgs.kdePackages.breeze;
    name = "breeze_cursors";
    size = 24;
    gtk.enable = true;
    dotIcons.enable = false;
  };

  # GTK settings
  gtk = {
    enable = true;
    font = {
      name = "Adwaita Sans";
      size = 10;
    };
    iconTheme = {
      package = pkgs.kdePackages.breeze-icons;
      name = "breeze-dark";
    };
    gtk3.extraConfig = {
      gtk-application-prefer-dark-theme = true;
      gtk-decoration-layout = buttonLayout;
    };
    gtk4.extraConfig = {
      gtk-application-prefer-dark-theme = true;
      gtk-decoration-layout = buttonLayout;
    };
  };

  dconf.settings."org/gnome/desktop/wm/preferences".button-layout = buttonLayout;

  home.stateVersion = "26.05";
}
