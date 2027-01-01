{ inputs, ... }:
{
  imports = [
    (inputs.flake-file.flakeModules.dendritic or { })
    (inputs.den.flakeModules.dendritic or { })
  ];

  flake-file = {
    description = "Trent's Nix configuration, built on Den";
    inputs = {
      den.url = "github:denful/den";
      flake-file.url = "github:denful/flake-file";
      nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
      home-manager = {
        url = "github:nix-community/home-manager";
        inputs.nixpkgs.follows = "nixpkgs";
      };
    };
  };

  # Declare systems explicitly so public perSystem outputs (devShells.nix,
  # formatter) do not force den.hosts or lazy private flake inputs.
  den.systems = [
    "x86_64-linux"
    "aarch64-linux"
  ];

  perSystem =
    { pkgs, ... }:
    {
      formatter = pkgs.alejandra;
    };
}
