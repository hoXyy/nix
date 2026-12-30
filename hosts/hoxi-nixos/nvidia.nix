{ pkgs, ... }:
{
  # NVIDIA drivers
  hardware = {
    graphics = {
      enable = true;
      enable32Bit = true;
    };

    nvidia = {
      modesetting.enable = true;
      powerManagement.enable = true;
      nvidiaSettings = true;
      open = true;
      package = pkgs.nvidia_cachyos;
    };

    nvidia-container-toolkit.enable = true;
  };

  environment.sessionVariables.__GL_SHADER_DISK_CACHE_SIZE = "10000000000"; # GPU shader cache size

  services.xserver.videoDrivers = [ "nvidia" ];
}
