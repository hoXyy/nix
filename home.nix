{
  config,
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
      "${pkgs._1password-gui}/share/applications/1password.desktop"
    ];
  };

  # Fallback cursor
  home.file.".local/share/icons/default" = {
    source = "${pkgs.kdePackages.breeze}/share/icons/breeze_cursors/";
    recursive = true;
  };

  home.stateVersion = "26.05";
}
