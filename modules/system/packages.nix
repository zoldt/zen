{ inputs, packages, ... }:
{
  flake-file.inputs.packages = {
    url = "github:zoldt/packages.nix";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  imports = [ (inputs.den.namespace "packages" [ inputs.packages ]) ];

  den.schema.conf.imports = [ packages.schema.conf ];
}
