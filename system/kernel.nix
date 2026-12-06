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

    # Load NVIDIA early so Plymouth isn't interrupted when the GPU driver takes over.
    initrd.kernelModules = [
      "nvidia"
      "nvidia_modeset"
      "nvidia_uvm"
      "nvidia_drm"
    ];

    # Expose /dev/ntsync so Proton can use native NT sync primitives (less stutter).
    kernelModules = [ "ntsync" ];

    # Disable powersaving on Wi-Fi card
    extraModprobeConfig = ''
      options rtw89_core disable_ps_mode=y
      options rtw89_pci disable_aspm_l1=y disable_aspm_l1ss=y
    '';
  };
}
