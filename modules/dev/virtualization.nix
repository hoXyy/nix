{ pkgs, ... }:
{
  virtualisation.libvirtd = {
    enable = true;
    qemu.swtpm.enable = true; # Emulated TPM, needed for Windows 11 guests
  };

  # Pass USB devices into a VM from the SPICE viewer.
  virtualisation.spiceUSBRedirection.enable = true;

  # Manage VMs without a password prompt.
  users.users.hoxi.extraGroups = [ "libvirtd" ];

  programs.virt-manager.enable = true;

  # Podman with a `docker` CLI alias; GPU access comes from nvidia-container-toolkit in hosts/hoxi-nixos/nvidia.nix.
  virtualisation.podman = {
    enable = true;
    dockerCompat = true;
  };

  # Resolve short image names like `ubuntu` to Docker Hub.
  virtualisation.containers.registries.settings.unqualified-search-registries = [ "docker.io" ];

  environment.systemPackages = with pkgs; [
    podman-compose
    lazydocker
  ];
}
