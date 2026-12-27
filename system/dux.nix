{
  # Binary cache for Dux's Qt runtime, which takes a while to build.
  # Settings are in home/dux.nix and system/greeter.nix.
  nix.settings = {
    extra-substituters = [ "https://nix-cache.duxlabs.dev" ];
    extra-trusted-public-keys = [ "dux-1:lrBykuzHKu9F6WsCbK83C9/uOrfqUY1kflRZtrUcMF0=" ];
  };

  # User details and profile pictures, for Dux and the login screen
  services.accounts-daemon.enable = true;
}
