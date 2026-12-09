{
  description = "NixOS Configuration";

  inputs = {
    # Use the nixos.org tarballs for nixpkgs (see: https://discourse.nixos.org/t/psa-use-nixos-org-tarballs-for-your-flake-inputs/79950)
    nixpkgs.url = "https://channels.nixos.org/nixos-unstable/nixexprs.tar.zst";

    conflux-icon-theme = {
      url = "github:MoshiurRahmanAdib/Conflux-Icon-Theme";
      flake = false;
    };
    
    vscode-server = {
      url = "github:nix-community/nixos-vscode-server";
    };

    nixos-wsl = {
      url = "github:nix-community/nixos-wsl";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    zen-browser = {
      url = "github:youwen5/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    lanzaboote = {
      url = "github:nix-community/lanzaboote/v1.1.0";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    adwair = {
      url = "github:NAXLAB/adwair-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    
    nix-jetbrains-plugins = {
      url = "github:nix-community/nix-jetbrains-plugins";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    negpy = {
      url = "github:marcinz606/NegPy";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    winpodx = {
      url = "github:kernalix7/winpodx";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    claude-code = {
      url = "github:sadjow/claude-code-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { nixpkgs, home-manager, lanzaboote, ... }@inputs: let
    # Auto discover hosts
    hostNames = builtins.filter
      (name: builtins.pathExists (./hosts + "/${name}/default.nix"))
      (builtins.attrNames (builtins.readDir ./hosts));

    hostSystems = {
      desktop = "x86_64-linux";
      thinkpad = "x86_64-linux";
      wsl = "x86_64-linux";
    };

    systemFor = hostname:
      if builtins.hasAttr hostname hostSystems
      then builtins.getAttr hostname hostSystems
      else throw "Missing system mapping for host '${hostname}' in `hostSystems`";
  in {
    # Build NixOS configurations for each host
    nixosConfigurations = builtins.listToAttrs (map (hostname: {
        name = hostname;
        value = nixpkgs.lib.nixosSystem {
            specialArgs = { inherit inputs; };
            modules = [
              ({ ... }: {
                nixpkgs.hostPlatform = systemFor hostname;
              })
              lanzaboote.nixosModules.lanzaboote
              ./hosts/${hostname}/default.nix
              home-manager.nixosModules.home-manager {
                home-manager = {
                   useUserPackages = true;
                   useGlobalPkgs = true;
                   extraSpecialArgs = { inherit inputs; };
                };
              }
            ];
        };
    }) hostNames);
  };
}
