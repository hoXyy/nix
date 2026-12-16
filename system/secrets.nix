{
  # Stores the secrets apps ask the system to keep, instead of KWallet.
  # Unlocked with the login password. `oo7-cli` shows what's in it.
  services.oo7.enable = true;

  # Browsers and sandboxed apps get their encryption key through this portal.
  xdg.portal.config.umbriel."org.freedesktop.impl.portal.Secret" = [ "oo7-portal" ];
}
