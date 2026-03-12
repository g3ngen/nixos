{
  description = "Bunker PC Flake Configuration";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    impermanence.url = "github:nix-community/impermanence";
    nix-mineral.url = "github:cynicsketch/nix-mineral"; # 
  };

  outputs = { self, nixpkgs, impermanence, nix-mineral, ... }@inputs: {
    nixosConfigurations.user = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      specialArgs = { inherit inputs; }; # 
      modules = [
        ./configuration.nix
        impermanence.nixosModules.impermanence # 
        nix-mineral.nixosModules.nix-mineral # 
      ];
    };
  };
}
