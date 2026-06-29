{
  description = "Nix package and NixOS module for Turnip in Droidspaces Android containers";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";
  };

  outputs =
    {
      self,
      nixpkgs,
    }:
    let
      lib = nixpkgs.lib;
      systems = [ "aarch64-linux" ];
      forAllSystems = lib.genAttrs systems;
    in
    {
      packages = forAllSystems (
        system:
        let
          pkgs = import nixpkgs { inherit system; };
        in
        rec {
          mesa-for-android-container = pkgs.callPackage ./packages/mesa-for-android-container.nix { };
          default = mesa-for-android-container;
        }
      );

      overlays.default = final: _prev: {
        mesa-for-android-container = final.callPackage ./packages/mesa-for-android-container.nix { };
      };

      nixosModules = rec {
        droidspaces-turnip = import ./modules/droidspaces-turnip.nix;
        default = droidspaces-turnip;
      };
    };
}
