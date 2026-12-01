{ unstable, ... }: {
  services = {
    asusd = {
      package = unstable.asusctl;
      enable = true;
    };
  };
}
