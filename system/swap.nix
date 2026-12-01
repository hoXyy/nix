{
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
}
