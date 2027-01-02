# Wire zoldt/clusters.nix flake input and Den namespace.
{ inputs, ... }:
{
  flake-file.inputs.clusters.url = "github:zoldt/clusters.nix";

  imports = [
    (inputs.den.namespace "clusters" [ inputs.clusters ])
  ];
}
