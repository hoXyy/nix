{
  boot.loader = {
    efi.canTouchEfiVariables = true;
    systemd-boot = {
      enable = true;
      configurationLimit = 10;
      # Don't allow editing the kernel command line at boot (`init=/bin/sh` = root shell).
      editor = false;
    };
  };

  # Wipe /tmp on every boot.
  boot.tmp.cleanOnBoot = true;
}
