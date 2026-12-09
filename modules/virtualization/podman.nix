{ lib, pkgs, ... }: {
  environment.systemPackages = with pkgs; [
    dive
    podman-tui
    podman-compose
  ];

  virtualisation = { 
    containers.enable = true;
    
    podman = {
      enable = true;
      dockerCompat = true;
      defaultNetwork.settings.dns_enabled = true;
    };
  };

  # Don't socket-activate the rootful Podman API daemon (podman.service).
  # To use the rootful API on demand: `sudo systemctl start podman.socket`.
  systemd.sockets.podman.wantedBy = lib.mkForce [ ];
}