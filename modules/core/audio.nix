{ config, pkgs, ... }:
{
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  # Virtual microphone with noise suppression ("NoiseTorch Microphone").
  programs.noisetorch.enable = true;

  environment.systemPackages = [
    config.services.pipewire.package.jack # pw-jack wrapper for JACK apps
    pkgs.pavucontrol
  ];
}
