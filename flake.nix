{
  description = "rahul's NixOS homelab server (HP Victus 16)";

  inputs = {
    # Stable release for the host. Bump this (and run `nix flake update`)
    # when moving to a new NixOS release.
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.05";

    # Unstable, only for the odd package that needs to be newer
    # (e.g. llama.cpp later). Use it as `pkgs.unstable.<name>`.
    nixpkgs-unstable.url = "github:nixos/nixpkgs/nixos-unstable";
  };

  outputs = { nixpkgs, ... }@inputs:
    let
      system = "x86_64-linux";

      unstableOverlay = {
        nixpkgs.overlays = [
          (final: prev: {
            unstable = import inputs.nixpkgs-unstable {
              inherit system;
              config.allowUnfree = true;
            };
          })
        ];
      };
    in
    {
      nixosConfigurations.victus = nixpkgs.lib.nixosSystem {
        inherit system;
        specialArgs = { inherit inputs; };
        modules = [
          unstableOverlay
          ./hosts/victus
          ./nixos/configuration.nix
        ];
      };

      formatter.${system} = nixpkgs.legacyPackages.${system}.nixpkgs-fmt;
    };
}
