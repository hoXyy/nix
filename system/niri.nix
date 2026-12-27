{
  config,
  lib,
  pkgs,
  ...
}:
{
  # Adds the niri session to the login screen.
  # Settings and keybinds are in home/niri.nix.
  programs.niri = {
    enable = true;
    # From Chaotic: passing keys through, binding Super on its own and apps' global
    # shortcuts aren't in a release yet (26.04).
    package = pkgs.niri_git;
    useNautilus = false; # KDE's file picker instead, see below
  };

  # KDE's file picker and secrets in oo7; the rest stays as the niri module sets it up
  xdg.portal.config.niri = {
    "org.freedesktop.impl.portal.FileChooser" = lib.mkForce [ "kde" ];
    "org.freedesktop.impl.portal.Secret" = lib.mkForce [ "oo7-portal" ];
  };
  # The niri module turns this on, but secrets are in oo7 (system/secrets.nix)
  services.gnome.gnome-keyring.enable = false;

  # Plasma sets the first two up itself; without them KDE apps lose their theme
  # and Dolphin can't find apps for "Open with".
  environment.sessionVariables = {
    QT_QPA_PLATFORMTHEME = "kde";
    XDG_MENU_PREFIX = "plasma-";
    NIXOS_OZONE_WL = "1"; # Electron/Chromium apps on Wayland
  };

  # KDE apps use Breeze cursors unless told otherwise. Same as in home/gtk.nix
  environment.etc."xdg/kcminputrc".text = ''
    [Mouse]
    cursorTheme=Adwaita
  '';

  # Opens links and files through the portal, so outside of Steam's sandbox. A Helium started in
  # there uses the same profile but can't see its policies, and removes the forced extensions.
  xdg.portal.xdgOpenUsePortal = true;

  # Fakes key presses for the Discord mute bind in home/niri.nix.
  # Anything in the ydotool group can do that.
  programs.ydotool.enable = true;
  users.users.hoxi.extraGroups = [ config.programs.ydotool.group ];

  # Without this the NVIDIA driver holds on to VRAM niri has freed, up to about 1 GB.
  # The driver already does the same for Hyprland and others, but not for niri:
  # https://niri-wm.github.io/niri/Nvidia.html
  environment.etc."nvidia/nvidia-application-profiles-rc.d/50-niri.json".text = builtins.toJSON {
    rules = [
      {
        pattern = {
          feature = "procname";
          matches = "niri";
        };
        profile = "No VidMem Reuse (niri)";
      }
    ];
    profiles = [
      {
        name = "No VidMem Reuse (niri)";
        settings = [
          {
            key = "GLVidHeapReuseRatio";
            value = 0;
          }
        ];
      }
    ];
  };
}
