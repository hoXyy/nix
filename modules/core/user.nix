{
  # Don't forget to set a password with `passwd`.
  # The shell is set in modules/dev/zsh.nix; some modules add groups of their own.
  users.users.hoxi = {
    isNormalUser = true;
    description = "hoxi";
    extraGroups = [
      "networkmanager"
      "wheel"
      "input"
    ];
  };

  # Enter the sudo password once for all terminals, not per terminal.
  security.sudo.extraConfig = ''
    Defaults timestamp_type=global
  '';

  # Avatar (login screen, lock screen)
  home-manager.users.hoxi.home.file.".face.icon".source = ./avatar.jpg;
  systemd.tmpfiles.rules = [
    "d /var/lib/AccountsService/icons 0755 root root -"
    "d /var/lib/AccountsService/users 0700 root root -"
    "C+ /var/lib/AccountsService/icons/hoxi 0644 root root - ${./avatar.jpg}"
    "f+ /var/lib/AccountsService/users/hoxi 0600 root root - [User]\\nIcon=/var/lib/AccountsService/icons/hoxi\\n"
  ];
}
