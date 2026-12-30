{ inputs, ... }:
{
  # The daemon; the apps are installed per user, by nix-flatpak
  services.flatpak.enable = true;

  home-manager.users.hoxi = {
    imports = [ "${inputs.nix-flatpak}/modules/home-manager.nix" ];

    services.flatpak = {
      enable = true;
      packages = [
        "it.mijorus.gearlever"
        "com.fastmail.Fastmail"
      ];
    };
  };
}
