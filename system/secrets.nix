{
  # Stores the secrets apps ask the system to keep, instead of KWallet.
  # Unlocked with the login password. `oo7-cli` shows what's in it.
  # The portal browsers and sandboxed apps use for it is picked in system/plasma.nix
  # (system/hyprland.nix under Hyprland), and KWallet is turned off in home/plasma.nix.
  services.oo7.enable = true;
}
