{ pkgs, ... }:
{
  # Only things Plasma itself needs. To turn Plasma on or off, (un)comment this file in
  # configuration.nix, home/plasma.nix in home.nix, and plasma-manager (twice) in
  # flake.nix. What should stay without it
  # (Dolphin, KDE's file picker, ...) is in kde-apps.nix.
  services.desktopManager.plasma6.enable = true;

  # Remove some Plasma stuff I don't need
  programs.kde-pim.enable = false;

  environment.plasma6.excludePackages = with pkgs.kdePackages; [
    discover
    khelpcenter
    krdp
    kcalc
  ];

  environment.systemPackages = [
    pkgs.kdePackages.plasma-thunderbolt # Thunderbolt panel for KDE settings
  ];

  # Lets the Plasma Integration browser extension (system/browser.nix) talk to Plasma
  environment.etc."chromium/native-messaging-hosts/org.kde.plasma.browser_integration.json".source =
    "${pkgs.kdePackages.plasma-browser-integration}/etc/chromium/native-messaging-hosts/org.kde.plasma.browser_integration.json";
}
