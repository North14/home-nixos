{
  description = "NixOS configuration for home-pc (Niri + Dux Shell)";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs =
    {
      self,
      nixpkgs,
      ...
    }@inputs:
    let
      system = "x86_64-linux";
      flakeDir = "/home/artifact/Documents/home-nixos";
    in
    {
      nixosConfigurations = {
        home-pc = nixpkgs.lib.nixosSystem {
          inherit system;
          specialArgs = {
            inherit inputs flakeDir;
          };
          modules = [
            ./hosts/home-pc
          ];
        };

        laptop-pc = nixpkgs.lib.nixosSystem {
          inherit system;
          specialArgs = {
            inherit inputs flakeDir;
          };
          modules = [
            ./hosts/laptop-pc
          ];
        };
      };
    };
}
