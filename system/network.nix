{
  networking.hostName = "hoxi-nixos"; # Define your hostname.

  # Enable networking
  networking.networkmanager = {
    enable = true;
    wifi.powersave = false;
  };
}
