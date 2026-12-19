{ lib, pkgs, ... }:
let
  # Discord's "Toggle Mute" keybind, as Discord registers it through the global shortcuts
  # portal. If the Delete bind below does nothing, check the names with
  #   qdbus org.kde.kglobalaccel /kglobalaccel org.kde.KGlobalAccel.allComponents
  #   qdbus org.kde.kglobalaccel /component/discord org.kde.kglobalaccel.Component.shortcutNames
  discordComponent = "discord";
  discordShortcut = "discord-toggle-mute";
in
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
  # the key, so triggerhappy watches the keyboard instead (without grabbing it) and
  # presses Discord's shortcut over D-Bus. Leave that shortcut without a key in
  # System Settings > Shortcuts, or set one that's never pressed.
  services.triggerhappy = {
    enable = true;
    user = "hoxi"; # to reach my session's D-Bus
    bindings = [
      {
        keys = [ "DELETE" ];
        event = "press";
        cmd = lib.concatStringsSep " " [
          "env DBUS_SESSION_BUS_ADDRESS=unix:path=/run/user/1000/bus"
          "${pkgs.systemd}/bin/busctl --user call org.kde.kglobalaccel"
          "/component/${discordComponent} org.kde.kglobalaccel.Component"
          "invokeShortcut s ${discordShortcut}"
        ];
      }
    ];
  };
}
