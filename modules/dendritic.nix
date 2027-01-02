# Flake-file, Den, core inputs, and packages namespace bootstrap.
{ inputs, ... }:
{
  imports = [
    inputs.flake-file.flakeModules.dendritic
    inputs.den.flakeModules.dendritic
    (inputs.den.namespace "packages" [ inputs.packages ])
  ];

  flake-file = {
    description = "Trent's Nix configuration, built on Den";

    inputs = {
      den.url = "github:denful/den";
      flake-file.url = "github:denful/flake-file";
      nixpkgs.url = "https://channels.nixos.org/nixos-unstable/nixexprs.tar.zst";
      home-manager = {
        url = "github:nix-community/home-manager";
        inputs.nixpkgs.follows = "nixpkgs";
      };
      packages.url = "github:zoldt/packages.nix";
    };
  };

  perSystem =
    { pkgs, ... }:
    {
      formatter = pkgs.nixfmt-tree;
    };
}
