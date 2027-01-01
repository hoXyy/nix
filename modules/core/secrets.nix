{
  # Stores the secrets apps ask the system to keep, instead of KWallet.
  # Unlocked with the login password. `oo7-cli` shows what's in it.
  # The portal browsers and sandboxed apps use for it is picked in modules/desktop
  # (niri and plasma.nix).
  services.oo7.enable = true;

  programs.gnupg.agent = {
    enable = true;
    enableSSHSupport = false;
  };
}
