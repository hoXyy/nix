{ pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    # Files and archives
    micro-full
    bat
    file
    fzf
    jq
    tree
    unzip
    zip
    p7zip
    unrar
    wget

    # System info and hardware
    btop
    compsize
    dnsutils
    fastfetch
    lm_sensors
    lsof
    nvme-cli
    nvtopPackages.full
    pciutils
    psmisc
    smartmontools
    usbutils

    # Desktop, from the terminal
    libnotify
    wl-clipboard
  ];

  programs.mtr.enable = true;

  # Index man pages so `man -k` / `apropos` work.
  documentation.man.cache.enable = true;
}
