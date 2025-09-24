{
  description = "My NixOS and home-manager configurations";
  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    stylix.url = "github:danth/stylix";
    stylix.inputs.nixpkgs.follows = "nixpkgs";

    spicetify-nix.url = "github:Gerg-L/spicetify-nix";

    rust-overlay.url = "github:oxalica/rust-overlay";
  };
  outputs =
    inputs @ { self
    , nixpkgs
    , home-manager
    , rust-overlay
    , ...
    }:
    let
      inherit (nixpkgs) lib;
      system = "x86_64-linux";
      pkgs = import nixpkgs {
        inherit system;
        overlays = [ rust-overlay.overlays.default ];
      };
    in
    {
      nixosConfigurations = {
        default = lib.nixosSystem {
          system = "x86_64-linux";
          specialArgs = {
            inherit inputs;
            inherit system;
            profilePath = ./profiles/laptop.nix;
            hwConfigPath = ./hw.nix;
            pkgs = import nixpkgs {
              inherit system;
              config.allowUnfree = true;
            };
          };
          modules = [
            ./configuration.nix
          ];
        };
      };
      homeConfigurations."laptop" = home-manager.lib.homeManagerConfiguration {
        inherit pkgs;

        extraSpecialArgs = {
          inherit inputs;
        };

        modules = [
          ./home
          ./home/profiles/laptop.nix
          inputs.stylix.homeModules.stylix
        ];
      };
    };
}
