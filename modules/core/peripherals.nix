{ pkgs, ... }:
let
  sh = pkgs.runtimeShell;
  hdaPowerSave = "/sys/module/snd_hda_intel/parameters/power_save";
in
{
  # Bluetooth, Thunderbolt, printers, firmware updates
  hardware.bluetooth.enable = true;
  services.hardware.bolt.enable = true;
  services.printing.enable = true;
  services.fwupd.enable = true;
  hardware.enableRedistributableFirmware = true;

  environment.systemPackages = [ pkgs.headsetcontrol ];
  services.udev.packages = [
    pkgs.headsetcontrol # Needed for headsetcontrol to work
  ];

  # udev rules for QMK bootloaders (STM32 DFU etc.), so firmware can be flashed
  # without root, e.g. from the Keychron Launcher.
  hardware.keyboard.qmk.enable = true;

  services.udev.extraRules = ''
    # Let the logged-in user open Keychron keyboards/receivers over hidraw,
    # needed for WebHID tools like the Keychron Launcher.
    KERNEL=="hidraw*", SUBSYSTEM=="hidraw", ATTRS{idVendor}=="3434", MODE="0660", TAG+="uaccess"

    # Turn off HD-Audio power saving while on AC, so sound doesn't pop or cut in after
    # silence; restore the 10s default on battery (CachyOS default, simplified).
    ACTION=="add", SUBSYSTEM=="sound", KERNEL=="card*", DRIVERS=="snd_hda_intel", RUN+="${sh} -c 'grep -qx 1 /sys/class/power_supply/ADP0/online && echo 0 > ${hdaPowerSave} || true'"
    SUBSYSTEM=="power_supply", KERNEL=="ADP0", ENV{POWER_SUPPLY_ONLINE}=="1", TEST=="${hdaPowerSave}", RUN+="${sh} -c 'echo 0 > ${hdaPowerSave}'"
    SUBSYSTEM=="power_supply", KERNEL=="ADP0", ENV{POWER_SUPPLY_ONLINE}=="0", TEST=="${hdaPowerSave}", RUN+="${sh} -c 'echo 10 > ${hdaPowerSave}'"
  '';
}
