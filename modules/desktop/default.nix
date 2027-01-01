{ config, lib, ... }:
{
  imports = [
    ./default-apps.nix
    ./dux
    ./fonts.nix
    ./greeter.nix
    ./gtk.nix
    ./kde-apps.nix
    ./niri
    ./plasma.nix
  ];

  options.my.desktop = lib.mkOption {
    type = lib.types.enum [
      "niri"
      "plasma"
    ];
    default = "plasma";
    description = "Which desktop to use. niri comes with Dux.";
  };

  # For every desktop
  config = {
    # Show the desktop in the boot menu. Only specialisations get their name there by default.
    system.nixos.tags = [ config.my.desktop ];

    environment.sessionVariables.NIXOS_OZONE_WL = "1"; # Electron/Chromium apps on Wayland

    # Opens links and files through the portal, so outside of Steam's sandbox. A Helium started in
    # there uses the same profile but can't see its policies, and removes the forced extensions.
    xdg.portal.xdgOpenUsePortal = true;
  };
}
