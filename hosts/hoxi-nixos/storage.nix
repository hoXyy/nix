{
  services.btrfs.autoScrub.enable = true;

  fileSystems = {
    "/".options = [
      "compress=zstd:1"
      "noatime"
    ];
    "/home".options = [
      "compress=zstd:1"
      "noatime"
    ];
    "/nix".options = [
      "compress=zstd:1"
      "noatime"
    ];
  };

  fileSystems."/mnt/data" = {
    device = "/dev/disk/by-uuid/daf601a5-5862-490a-ad59-84141e26b5f4";
    fsType = "btrfs";
    options = [
      "nofail" # if the drive is missing or broken, boot continues instead of dropping to emergency mode
      "noatime" # don't write a timestamp every time a file is read
      "compress=zstd:1" # transparent compression for new writes
    ];
  };

  swapDevices = [
    {
      device = "/swapfile";
      size = 32 * 1024; # in MiB
    }
  ];

  # Zswap: compressed RAM cache in front of the swapfile.
  boot.zswap = {
    enable = true;
    compressor = "lz4hc";
  };

  # Enable NTFS and exFAT support.
  boot.supportedFilesystems = [
    "ntfs"
    "exfat"
  ];

  # Watch drive health and pop a desktop notification if a disk starts failing.
  services.smartd = {
    enable = true;
    notifications.systembus-notify.enable = true;
  };
}
