{
  description = "My NixOS Configuration";

  inputs = {
    # nixos
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

    # nixvim
    nixvim.url = "github:nix-community/nixvim/nixos-26.11";

    llm-agents.url = "github:numtide/llm-agents.nix";

    # sops-nix
    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    
    # home-manager
    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # noctalia
    noctalia.url = "github:noctalia-dev/noctalia/v5.7.0";

    # noctalia-greeter
    noctalia-greeter = {
      url = "github:noctalia-dev/noctalia-greeter";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # office365_flake
    office365.url = "github:Tombert/office365_flake";
  };

  outputs = { self, nixpkgs, home-manager, ... } @ inputs:
    let
      mkHost = host: nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";

        specialArgs = {
          inherit inputs;
        };

        modules = [
          ./hosts/${host}/configuration.nix

          home-manager.nixosModules.home-manager

          {
            home-manager = {
              useGlobalPkgs = true;
              useUserPackages = true;

              extraSpecialArgs = {
                inherit inputs;
              };

              users.kaku = import ./home/home.nix;
            };
          }
        ];
      };
    in
    {
      nixosConfigurations = {
        kaku-laptop = mkHost "laptop";
        kaku-desktop = mkHost "desktop";
        kaku-vm = mkHost "vm";
      };
    };
}
