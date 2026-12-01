{ pkgs, ... }: {
  # Use CachyOS kernel.
  boot = {
    kernelPackages = pkgs.linuxPackages_cachyos;

    plymouth = {
      enable = true;
    };

    consoleLogLevel = 3;
    kernelParams = [
      "nvidia-drm.modeset=1"
      "nvidia-drm.fbdev=1"
      "nvidia.NVreg_PreserveVideoMemoryAllocations=1"
      "quiet"
      "rd.udev.log_level=3"
      "rd.systemd.show_status=auto"
    ];

    initrd.verbose = false;

    # Load NVIDIA early so Plymouth isn't interrupted when the GPU driver takes over.
    initrd.kernelModules = [
      "nvidia"
      "nvidia_modeset"
      "nvidia_uvm"
      "nvidia_drm"
    ];
  };
}
