{ inputs, ... }:
{
  flake-file.inputs.packages = {
    url = "github:zoldt/packages.nix";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  den.aspects.custom-packages = {
    nixos = {
      imports = [ inputs.packages.nixosModules.default ];

      # Apply overlays on NixOS only; Home Manager inherits via `useGlobalPkgs = true`.
      nixpkgs.overlays = [ inputs.packages.overlays.default ];
    };

    provides.to-users.homeManager = {
      imports = [ inputs.packages.homeModules.default ];
    };
  };
}
