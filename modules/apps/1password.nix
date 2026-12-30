{ config, lib, ... }:
{
  programs = {
    _1password.enable = true;
    _1password-gui = {
      enable = true;
      polkitPolicyOwners = [ "hoxi" ];
    };
  };

  environment.etc = {
    "1password/custom_allowed_browsers" = {
      text = ''
        helium
        zen
      '';
      mode = "0755";
    };
  };

  # Own autostart entry so it starts in the tray and doesn't depend on the package's
  # .desktop filename.
  home-manager.users.hoxi.xdg.configFile."autostart/1password.desktop".text = ''
    [Desktop Entry]
    Type=Application
    Name=1Password
    Exec=${lib.getExe config.programs._1password-gui.package} --silent
    Icon=1password
    X-GNOME-Autostart-enabled=true
  '';
}
