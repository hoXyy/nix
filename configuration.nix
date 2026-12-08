# Edit this configuration file to define what should be installed on
# your system. Help is available in the configuration.nix(5) man page, on
# https://search.nixos.org/options and in the NixOS manual (`nixos-help`).

{
  config,
  pkgs,
  inputs,
  ...
}:

{
  imports = [
    # Include the results of the hardware scan.
    ./hardware-configuration.nix
    ./system/graphics.nix
    ./system/time-language.nix
    ./system/network.nix
    ./system/swap.nix
    ./system/asus.nix
    ./programs/games.nix
    ./programs/msvc-wine.nix
    ./programs/1password.nix
    ./programs/livesplit.nix
    ./programs/ghidra.nix
    ./system/btrfs-options.nix
    ./system/data-drive-mount.nix
    ./system/nix-ld.nix
    ./system/nix-index.nix
    ./system/kernel.nix
    ./system/virtualization.nix
    inputs.laminix.nixosModules.default
  ];

  # Use the systemd-boot EFI boot loader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.loader.systemd-boot.configurationLimit = 10;
  # Don't allow editing the kernel command line at boot (`init=/bin/sh` = root shell).
  boot.loader.systemd-boot.editor = false;

  # Wipe /tmp on every boot.
  boot.tmp.cleanOnBoot = true;

  # Enable NTFS and exFAT support.
  boot.supportedFilesystems = [
    "ntfs"
    "exfat"
  ];

  # Disable the X11 windowing system. I* think XWayland still stays with this on so it's fine.
  services.xserver.enable = false;

  # Use Plasma Login Manager as the display manager.
  services.displayManager.plasma-login-manager.enable = true;

  # Login screen wallpaper.
  environment.etc."plasmalogin.conf.d/50-wallpaper.conf".text = ''
    [Greeter]
    WallpaperPluginId=org.kde.image

    [Greeter][Wallpaper][org.kde.image][General]
    Image=file://${./home/wallpaper.png}
  '';

  # User avatar (login screen, lock screen, kickoff, System Settings).
  systemd.tmpfiles.rules = [
    "d /var/lib/AccountsService/icons 0755 root root -"
    "d /var/lib/AccountsService/users 0700 root root -"
    "C+ /var/lib/AccountsService/icons/hoxi 0644 root root - ${./home/avatar.jpg}"
    "f+ /var/lib/AccountsService/users/hoxi 0600 root root - [User]\\nIcon=/var/lib/AccountsService/icons/hoxi\\n"
  ];

  # Enable Plasma
  services.desktopManager.plasma6 = {
    enable = true;
  };

  # Remove some Plasma stuff I don't need
  programs.kde-pim.enable = false;

  environment.plasma6.excludePackages = with pkgs.kdePackages; [
    discover
    khelpcenter
    krdp
  ];

  nix = {
    optimise.automatic = true; # Optimize space by linking identical files in the store

    # Run builds at the lowest CPU and I/O priority so rebuilds don't lag games or the desktop.
    daemonCPUSchedPolicy = "idle";
    daemonIOSchedClass = "idle";

    settings = {
      # Enable flakes and the new nix CLI.
      experimental-features = [
        "nix-command"
        "flakes"
      ];

      # Numtide binary cache for llm-agents.nix packages (flake nixConfig isn't applied system-wide).
      extra-substituters = [ "https://cache.numtide.com" ];
      extra-trusted-public-keys = [
        "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
      ];

      warn-dirty = false;

      # Garbage-collect during builds if free space in the store drops below 10 GB.
      min-free = 10 * 1024 * 1024 * 1024;
      download-attempts = 3;

      # Show more of a failed build's log (default 25 lines).
      log-lines = 50;
    };
  };

  # Configure keymap in X11
  services.xserver.xkb = {
    layout = "pl";
    variant = "";
  };

  # Configure console keymap
  console.keyMap = "pl2";

  # Enable CUPS to print documents.
  services.printing.enable = true;

  # Enable sound with pipewire.
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  # Virtual microphone with noise suppression ("NoiseTorch Microphone").
  programs.noisetorch.enable = true;

  # Don't wait 90s on "A stop job is running..." at shutdown.
  systemd.settings.Manager.DefaultTimeoutStopSec = "15s";

  # Cap the persistent journal size.
  services.journald.settings.Journal.SystemMaxUse = "500M";

  # Delete crash dumps older than 3 days (`coredumpctl list` shows recent ones).
  systemd.tmpfiles.settings."10-coredump-cleanup"."/var/lib/systemd/coredump".e.age = "3d";

  # Enter the sudo password once for all terminals, not per terminal.
  security.sudo.extraConfig = ''
    Defaults timestamp_type=global
  '';

  # Index man pages so `man -k` / `apropos` work.
  documentation.man.cache.enable = true;

  # Let systemd-oomd kill a runaway process under memory pressure instead of the desktop freezing.
  systemd.oomd = {
    enableUserSlices = true;
    enableSystemSlice = true;
  };

  programs.zsh.enable = true;

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users."hoxi" = {
    isNormalUser = true;
    description = "hoxi";
    extraGroups = [
      "networkmanager"
      "wheel"
      "input"
    ];
    shell = pkgs.zsh;
  };

  # Set Konsole as default terminal
  xdg.terminal-exec = {
    enable = true;
    settings = {
      KDE = [
        "org.kde.konsole.desktop"
      ];

      default = [
        "org.kde.konsole.desktop"
      ];
    };
  };

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  nixpkgs.config.microsoftVisualStudioLicenseAccepted = true;
  programs.msvc-wine.enable = true;

  # Enable Breeze cursors as the fallback
  xdg.icons.fallbackCursorThemes = [ "breeze_cursors" ];

  # Enable Laminix for better KDE performance
  environment.laminix = {
    enable = true;
  };

  # Point <nixpkgs> (legacy nix-shell etc.) at the flake's nixpkgs instead of channels.
  nix.nixPath = [ "nixpkgs=${pkgs.path}" ];

  # System packages to install
  environment.systemPackages = with pkgs; [
    micro-full
    headsetcontrol
    fastfetch
    nvtopPackages.full
    tree
    btop
    file
    pciutils
    usbutils
    lsof
    psmisc
    jq
    nvme-cli
    compsize
    dnsutils
    unzip
    zip
    p7zip
    unrar
    wget
    wl-clipboard
    lm_sensors
    smartmontools
    gparted
    fzf
    bat
    config.services.pipewire.package.jack # pw-jack wrapper for JACK apps
    kdePackages.plasma-thunderbolt # Thunderbolt panel for KDE settings
    pavucontrol
    firefoxpwa
    avidemux
    imagemagick
  ];

  services.udev.packages = [
    pkgs.headsetcontrol # Needed for headsetcontrol to work
  ];

  # Enable Flatpak, needed for nix-flatpak to work
  services.flatpak.enable = true;

  # Enable fwupd
  services.fwupd.enable = true;

  # Watch drive health and pop a desktop notification if a disk starts failing.
  services.smartd = {
    enable = true;
    notifications.systembus-notify.enable = true;
  };

  # Enable Bolt daemon for Thunderbolt
  services.hardware.bolt.enable = true;

  # Fonts stuff
  fonts = {
    enableDefaultPackages = true;
    packages = with pkgs; [
      nerd-fonts.jetbrains-mono
      vista-fonts
      corefonts
      carlito
      caladea
    ];
    fontDir.enable = true;
    fontconfig.useEmbeddedBitmaps = true;
  };

  # Enable AppImages
  programs.appimage = {
    enable = true;
    binfmt = true;
  };

  # Enable Bluetooth
  hardware.bluetooth.enable = true;

  environment.sessionVariables = {
    __GL_SHADER_DISK_CACHE_SIZE = "10000000000"; # GPU shader cache size

    # Opt out of telemetry in dev tools that honor these.
    DO_NOT_TRACK = "1";
    GH_TELEMETRY = "0";
    DOTNET_CLI_TELEMETRY_OPTOUT = "1";
    NEXT_TELEMETRY_DISABLED = "1";
    ASTRO_TELEMETRY_DISABLED = "1";
    VERCEL_TELEMETRY_DISABLED = "1";
    STORYBOOK_DISABLE_TELEMETRY = "1";
    YARN_ENABLE_TELEMETRY = "0";
    WRANGLER_SEND_METRICS = "false";
    CHECKPOINT_DISABLE = "1";
    FLUTTER_SUPPRESS_ANALYTICS = "true";
  };

  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  programs.mtr.enable = true;
  programs.gnupg.agent = {
    enable = true;
    enableSSHSupport = false;
  };

  # Enable redist firmware
  hardware.enableRedistributableFirmware = true;

  # List services that you want to enable:

  # Enable the OpenSSH daemon.
  # services.openssh.enable = true;

  # Open ports in the firewall.
  # networking.firewall.allowedTCPPorts = [ ... ];
  # networking.firewall.allowedUDPPorts = [ ... ];
  # Or disable the firewall altogether.
  # networking.firewall.enable = false;

  # Copy the NixOS configuration file and link it from the resulting system
  # (/run/current-system/configuration.nix). This is useful in case you
  # accidentally delete configuration.nix.
  # system.copySystemConfiguration = true;

  # This option defines the first version of NixOS you have installed on this particular machine,
  # and is used to maintain compatibility with application data (e.g. databases) created on older NixOS versions.
  #
  # Most users should NEVER change this value after the initial install, for any reason,
  # even if you've upgraded your system to a new NixOS release.
  #
  # This value does NOT affect the Nixpkgs version your packages and OS are pulled from,
  # so changing it will NOT upgrade your system - see https://nixos.org/manual/nixos/stable/#sec-upgrading for how
  # to actually do that.
  #
  # This value being lower than the current NixOS release does NOT mean your system is
  # out of date, out of support, or vulnerable.
  #
  # Do NOT change this value unless you have manually inspected all the changes it would make to your configuration,
  # and migrated your data accordingly.
  #
  # For more information, see `man configuration.nix` or https://nixos.org/manual/nixos/stable/options#opt-system.stateVersion .
  system.stateVersion = "26.05"; # Did you read the comment?

}
