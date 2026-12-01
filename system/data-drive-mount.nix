{
  fileSystems."/mnt/data" = {
    device = "/dev/disk/by-uuid/daf601a5-5862-490a-ad59-84141e26b5f4";
    fsType = "btrfs";
    options = [
      "nofail"          # if the drive is missing or broken, boot continues instead of dropping to emergency mode
      "noatime"         # don't write a timestamp every time a file is read
      "compress=zstd:1"   # transparent compression for new writes
    ];
  };
}
