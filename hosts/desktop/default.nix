{ config, pkgs, lib, inputs, ... }: let
  hardwareConfig = ./hardware-configuration.nix;
  common = ../../modules/nixos/common.nix;
  desktopCommon = ../../modules/nixos/desktop.nix;
  nvidiaBeta = ../../modules/nvidia/beta.nix;
  bootloader = ../../modules/bootloaders/lanzaboote.nix;
  desktopEnv = ../../modules/desktop-environments/gnome.nix;
  podman = ../../modules/virtualization/podman.nix;
  qemu = ../../modules/virtualization/qemu.nix;
  flatpak = ../../modules/misc/flatpak.nix;
  tailscale = ../../modules/networking/tailscale.nix;
  steam = ../../modules/gaming/steam.nix;
  xpadneo = ../../modules/gaming/xpadneo.nix;
  hardening = ../../modules/security/hardening.nix;
  _1password = ../../modules/security/1password.nix;
  unifi = ../../modules/networking/unifi.nix;
in
{
  imports = lib.optional (builtins.pathExists hardwareConfig) hardwareConfig ++ [
    common
    desktopCommon
    nvidiaBeta
    bootloader
    desktopEnv
    podman
    qemu
    flatpak
    tailscale
    steam
    xpadneo
    hardening
    _1password
    unifi
  ];

  # CUDA binary cache
  nix.settings = {
    substituters = [
      "https://cache.nixos-cuda.org"
    ];
    trusted-public-keys = [
      "cache.nixos-cuda.org:74DUi4Ye579gUqzH4ziL9IyiJBlDpMRn9MBN8oNan9M="
    ];
  };

  # Networking
  networking.hostName = "ArmoryNix";
  networking.networkmanager.enable = true;
  networking.modemmanager.enable = false;
  services.acpid.enable = false;

  # Prevent time issue when dual-booting with Windows
  time.hardwareClockInLocalTime = true;

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users.armorynode = {
    isNormalUser = true;
    description = "ArmoryNode";
    extraGroups = [ "networkmanager" "wheel" "libvirtd" ];
  };

  # Add system packages  
  environment.systemPackages = with pkgs; [
    libgcc
    go
    python3 
    distrobox
    (ffmpeg-full.override { withUnfree = true; })
    nurl
    libvlc
    vlc
  ];

  # Set up Nu shell
  programs.bash = {
    interactiveShellInit = ''
      if [[ $(${pkgs.procps}/bin/ps --no-header --pid=$PPID --format=comm) != "nu" && -z ''${BASH_EXECUTION_STRING} ]]
      then
        shopt -q login_shell && LOGIN_OPTION='--login' || LOGIN_OPTION=""
        exec ${pkgs.nushell}/bin/nu $LOGIN_OPTION
      fi
    '';
  };

  programs.nix-ld = {
    enable = true;
    libraries = with pkgs; [
      icu
      krb5
    ];
  };

  # Configure home manager
  home-manager.users.armorynode = import ./home.nix;
}
