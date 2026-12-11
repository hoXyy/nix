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
    ./home/flatpak.nix
    ./home/plasma.nix
    ./home/zen.nix
  ];

  home.packages = with pkgs; [
    mpv
    spotify
    nixfmt
    nil
    (pkgs.callPackage ./pkgs/vapor-theme.nix { })
    (pkgs.callPackage ./pkgs/axolotl.nix { })
    headset-battery-indicator
    # Only for WebHID tools like the Keychron Launcher; Zen stays the default.
    (ungoogled-chromium.override { commandLineArgs = [ "--no-default-browser-check" ]; })
    discord
    android-tools
    kdePackages.kate
    kdePackages.kcalc
    kdePackages.filelight
  ];

  # Set up NH
  programs.nh = {
    enable = true;
    flake = "/home/hoxi/nixos-config/";
    clean = {
      enable = true;
      extraArgs = "--keep 5 --keep-since 7d";
    };
  };

  # XDG Autostart
  xdg.autostart = {
    enable = true;
    entries = [
      "${pkgs.discord}/share/applications/discord.desktop"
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

  # Fallback cursor
  home.file.".local/share/icons/default" = {
    source = "${pkgs.kdePackages.breeze}/share/icons/breeze_cursors/";
    recursive = true;
  };

  home.stateVersion = "26.05";
}
