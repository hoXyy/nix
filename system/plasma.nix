{
  config,
  lib,
  pkgs,
  ...
}:
{
  # Only things Plasma itself needs. To turn Plasma on or off, (un)comment this file in
  # configuration.nix, home/plasma.nix in home.nix, and plasma-manager (twice) in
  # flake.nix. What should stay without it
  # (Dolphin, KDE's file picker, ...) is in kde-apps.nix.
  services.desktopManager.plasma6.enable = true;

  # Plasma Login Manager as the login screen
  services.displayManager.plasma-login-manager.enable = true;

  # Login screen wallpaper
  environment.etc."plasmalogin.conf.d/50-wallpaper.conf".text = ''
    [Greeter]
    WallpaperPluginId=org.kde.image

    [Greeter][Wallpaper][org.kde.image][General]
    Image=file://${../home/wallpaper.png}
  '';

  # Run Electron/Chromium apps (Discord, VS Code, ...) on Wayland instead of XWayland
  environment.sessionVariables.NIXOS_OZONE_WL = "1";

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

  # Secrets stay in oo7 (system/secrets.nix), not KWallet. Don't unlock KWallet at login;
  # KWallet itself is turned off in home/plasma.nix.
  security.pam.services = {
    login.kwallet.enable = lib.mkForce false;
    kde.kwallet.enable = lib.mkForce false;
  };

  # Plasma's own portal choices, except secrets go to oo7 instead of KWallet
  xdg.portal.config.kde = {
    default = [ "kde" ];
    "org.freedesktop.impl.portal.Settings" = [
      "kde"
      "gtk"
    ];
    "org.freedesktop.impl.portal.Secret" = [ "oo7-portal" ];
    "org.freedesktop.impl.portal.Notification" = [ "plasmanotify" ];
  };

  # Delete mutes the mic in Discord and still deletes. Plasma's shortcuts always swallow
  # the key, so triggerhappy watches the keyboard instead (without grabbing it) and has
  # ydotool tap F19, which is Discord's "Toggle Mute" shortcut (set in home/plasma.nix).
  # KWin takes the F19 as that shortcut, so no app sees it.
  # Not KDE's D-Bus `invokeShortcut`: it only sends the press, and Discord waits for the release.
  # F19 because the default keymap turns F13-F18 and F20-F24 into other keys.
  services.triggerhappy = {
    enable = true;
    user = "hoxi"; # in the ydotool group, see below
    bindings = [
      {
        keys = [ "DELETE" ];
        event = "press";
        # 189 is KEY_F19: press, release
        cmd = "env YDOTOOL_SOCKET=${config.environment.variables.YDOTOOL_SOCKET} ${lib.getExe pkgs.ydotool} key 189:1 189:0";
      }
    ];
  };

  # Fakes key presses for the bind above. Anything in the ydotool group can do that.
  programs.ydotool.enable = true;
  users.users.hoxi.extraGroups = [ config.programs.ydotool.group ];
}
