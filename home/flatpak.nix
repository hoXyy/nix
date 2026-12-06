{ flatpak, ... }: {
  imports = [ "${flatpak}/modules/home-manager.nix" ];

  services.flatpak = {
    enable = true;
    packages = [
      "it.mijorus.gearlever"
      "com.fastmail.Fastmail"
    ];
  };
}
