{ pkgs, unstable, ... }:
let
  # Steam launch option: `dlss-swapper %command%`. Proton downloads NVIDIA's newest
  # DLSS files for the game and DXVK-NVAPI forces the latest presets (SR, RR, FG).
  dlss-swapper = pkgs.writeShellApplication {
    name = "dlss-swapper";
    text = ''
      export PROTON_ENABLE_NGX_UPDATER=1
      export DXVK_NVAPI_DRS_NGX_DLSS_RR_OVERRIDE=on
      export DXVK_NVAPI_DRS_NGX_DLSS_SR_OVERRIDE=on
      export DXVK_NVAPI_DRS_NGX_DLSS_FG_OVERRIDE=on
      export DXVK_NVAPI_DRS_NGX_DLSS_RR_OVERRIDE_RENDER_PRESET_SELECTION=render_preset_latest
      export DXVK_NVAPI_DRS_NGX_DLSS_SR_OVERRIDE_RENDER_PRESET_SELECTION=render_preset_latest
      exec "$@"
    '';
  };
in
{
  programs.steam = {
    enable = true;
    package = unstable.steam;

    # Proton builds kept up to date by Nix; ProtonPlus is still there for older versions.
    extraCompatPackages = [
      unstable.proton-ge-bin
      pkgs.proton-cachyos-bin_x86_64_v3
    ];

    # Wrapped so it also sees the Proton builds above.
    protontricks = {
      enable = true;
      package = unstable.protontricks;
    };

    remotePlay.openFirewall = true;
    localNetworkGameTransfers.openFirewall = true; # Copy games from other PCs on the LAN
  };
  programs.gamescope = {
    enable = true;
    package = unstable.gamescope;
  };
  programs.gamemode.enable = true;

  # Auto-renice games, Wine/Proton and background tasks using CachyOS's rules.
  services.ananicy = {
    enable = true;
    package = pkgs.ananicy-cpp;
    rulesProvider = pkgs.ananicy-rules-cachyos;
  };

  # sched_ext: CachyOS's latency-focused gaming scheduler. The kernel falls back to
  # its own scheduler if it crashes; `scxctl` switches schedulers live.
  /*
    services.scx-loader = {
      enable = true;
      config.default_sched = "scx_lavd";
    };
  */

  environment.systemPackages = with pkgs; [
    unstable.archipelago
    unstable.faugus-launcher
    unstable.protonplus
    (unstable.heroic.override {
      extraPkgs =
        unstable': with unstable'; [
          gamescope
          gamemode
        ];
    })
    chiaki-ng
    unstable.ppsspp
    unstable.rpcs3
    unstable.pcsx2
    vulkan-tools
    mangohud # FPS / frametime overlay: `mangohud %command%`
    mangojuice # GUI for MangoHud's config
    chatterino7
    dlss-swapper
    unstable.scopebuddy
    unstable.sc-controller # Steam Controller stuff
  ];

  home-manager.users.hoxi.xdg.autostart.entries = [
    "${unstable.steam}/share/applications/steam.desktop"
  ];
}
