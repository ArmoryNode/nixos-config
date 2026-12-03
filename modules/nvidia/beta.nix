{ config, pkgs, inputs, ... }: {
  # Enable NVIDIA support
  services.xserver.videoDrivers = [ "nvidia" ];
  hardware.nvidia = {
    modesetting.enable = true;
    powerManagement.enable = true;
    powerManagement.finegrained = false;
    open = true;
    nvidiaSettings = true;
    branch = "bleeding_edge";
  };

  # Enable OpenGL
  hardware.graphics.enable = true;
}
