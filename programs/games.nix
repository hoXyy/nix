{ pkgs, unstable, ... }: {
  programs.steam = {
    enable = true;
    package = unstable.steam;
  };
  programs.gamescope = {
    enable = true;
    package = unstable.gamescope;
  };
  programs.gamemode.enable = true;

  environment.systemPackages = with pkgs; [
    unstable.archipelago
    unstable.faugus-launcher
    unstable.protonplus
    unstable.protontricks
    (unstable.heroic.override {
      extraPkgs =
        unstable': with unstable'; [
          gamescope
          gamemode
        ];
    })
    unstable.chiaki-ng
    unstable.ppsspp
    unstable.rpcs3
    unstable.pcsx2
    vulkan-tools
  ];
}
