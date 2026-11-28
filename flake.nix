{
  description = "NixOS configuration for home-pc (Niri + Dux Shell)";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      home-manager,
      ...
    }@inputs:
    let
      system = "x86_64-linux";
      flakeDir = "/home/artifact/Documents/nixos-home";
    in
    {
      nixosConfigurations.home-pc = nixpkgs.lib.nixosSystem {
        inherit system;
        specialArgs = {
          inherit inputs flakeDir;
        };
        modules = [
          ./hosts/home-pc

          home-manager.nixosModules.home-manager
          {
            home-manager = {
              useGlobalPkgs = true;
              useUserPackages = true;
              backupFileExtension = "hm-bak";
              extraSpecialArgs = {
                inherit inputs flakeDir;
              };
              users.artifact = import ./home;
            };
          }
        ];
      };
    };
}
