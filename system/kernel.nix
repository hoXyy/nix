{ pkgs, ... }:
let
  sh = pkgs.runtimeShell;
  hdaPowerSave = "/sys/module/snd_hda_intel/parameters/power_save";
in
{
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
      "nvidia.NVreg_InitializeSystemMemoryAllocations=0" # Don't zero memory before GPU allocations (CachyOS default)
      "nowatchdog"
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

    # Intel TCO hardware watchdog: not needed on a desktop, frees a PMU counter (CachyOS default).
    blacklistedKernelModules = [ "iTCO_wdt" ];

    # Disable powersaving on Wi-Fi card
    extraModprobeConfig = ''
      options rtw89_core disable_ps_mode=y
      options rtw89_pci disable_aspm_l1=y disable_aspm_l1ss=y
    '';

    kernel.sysctl = {
      # All Magic SysRq keys, so Alt+SysRq+REISUB can safely reboot a frozen desktop.
      "kernel.sysrq" = 1;

      # CachyOS-Settings defaults
      "vm.dirty_bytes" = 268435456; # Cap unwritten data at 256 MB: fewer stalls on big writes
      "vm.dirty_background_bytes" = 67108864; # Start flushing at 64 MB
      "vm.vfs_cache_pressure" = 50; # Keep directory/inode cache in RAM longer
      "kernel.nmi_watchdog" = 0; # Frees a PMU counter, slightly less wakeup overhead

      # SteamOS defaults (the other two, split_lock and max_map_count, the kernel already sets)
      "net.ipv4.tcp_fin_timeout" = 5; # Games can reuse their port right after a crash/restart
      "kernel.sched_cfs_bandwidth_slice_us" = 3000; # Smaller CPU-quota slices
    };
  };

  # THP shrinker: with transparent_hugepage=always, split huge pages that are mostly
  # empty and reclaim the memory (CachyOS default).
  systemd.tmpfiles.settings."10-thp-shrinker"."/sys/kernel/mm/transparent_hugepage/khugepaged/max_ptes_none"."w!".argument =
    "409";

  # Turn off HD-Audio power saving while on AC, so sound doesn't pop or cut in after
  # silence; restore the 10s default on battery (CachyOS default, simplified).
  services.udev.extraRules = ''
    ACTION=="add", SUBSYSTEM=="sound", KERNEL=="card*", DRIVERS=="snd_hda_intel", RUN+="${sh} -c 'grep -qx 1 /sys/class/power_supply/ADP0/online && echo 0 > ${hdaPowerSave} || true'"
    SUBSYSTEM=="power_supply", KERNEL=="ADP0", ENV{POWER_SUPPLY_ONLINE}=="1", TEST=="${hdaPowerSave}", RUN+="${sh} -c 'echo 0 > ${hdaPowerSave}'"
    SUBSYSTEM=="power_supply", KERNEL=="ADP0", ENV{POWER_SUPPLY_ONLINE}=="0", TEST=="${hdaPowerSave}", RUN+="${sh} -c 'echo 10 > ${hdaPowerSave}'"
  '';
}
