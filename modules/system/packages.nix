# Thin Den namespace wiring for zoldt/packages.nix (custom non-AI packages and
# overlay applied on NixOS hosts so useGlobalPkgs shares it with Home Manager).
{ inputs, packages, ... }:
{
  imports = [ (inputs.den.namespace "packages" [ inputs.packages ]) ];

  flake-file.inputs.packages = {
    url = "github:zoldt/packages.nix";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  den.schema.conf.imports = [ packages.schema.conf ];
  den.schema.host.includes = [ packages.overlay ];
}
