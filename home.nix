{
  config,
  osConfig,
  lib,
  pkgs,
  unstable,
  flatpak,
  axolotl-src,
  headset-battery-indicator-src,
  llm-agents,
  ...
}:

{
  programs.home-manager.enable = true;
  home.username = "hoxi";
  home.homeDirectory = "/home/hoxi";

  imports = [
    ./home/zsh.nix
    ./home/git.nix
    ./home/obs.nix
    ./home/dev.nix
    ./home/vscode.nix
    ./home/flatpak.nix
    ./home/plasma.nix
    ./home/ghostty.nix
  ];

  home.packages = with pkgs; [
    haruna
    spotify
    nixfmt
    nil
    (pkgs.callPackage ./pkgs/vapor-theme.nix { })
    (pkgs.callPackage ./pkgs/axolotl.nix { src = axolotl-src; })
    (pkgs.callPackage ./pkgs/headset-battery-indicator.nix {
      src = headset-battery-indicator-src;
      inherit (unstable) headsetcontrol;
    })
    unstable.discord
    android-tools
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
      "${unstable.discord}/share/applications/discord.desktop"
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
