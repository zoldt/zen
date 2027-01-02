# Thin Den namespace wiring for zoldt/clusters.nix (k3s clusters + host schema).
{ inputs, clusters, ... }:
{
  imports = [ (inputs.den.namespace "clusters" [ inputs.clusters ]) ];

  flake-file.inputs.clusters = {
    url = "github:zoldt/clusters.nix";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  den.schema.host.imports = [ clusters.schema.host ];
}
