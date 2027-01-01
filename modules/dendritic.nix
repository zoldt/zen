{ inputs, lib, ... }:
{
  imports = [
    (inputs.flake-file.flakeModules.dendritic or { })
    (inputs.den.flakeModules.dendritic or { })
  ];

  flake-file = {
    description = "Trent's Nix configuration (zen)";
    inputs = {
      den.url = "github:denful/den";
      flake-file.url = "github:denful/flake-file";
      nixpkgs.url = lib.mkDefault "github:NixOS/nixpkgs/nixos-unstable";
      home-manager = {
        url = "github:nix-community/home-manager";
        inputs.nixpkgs.follows = "nixpkgs";
      };
    };
  };
}
