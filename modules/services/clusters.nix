{ inputs, clusters, ... }:
{
  # Private input: kept lazy so public outputs stay evaluable without
  # private-repo credentials.
  flake-file.inputs.clusters.url = "github:zoldt/clusters.nix";

  imports = [ (inputs.den.namespace "clusters" [ inputs.clusters ]) ];

  den.schema.host.imports = [ clusters.schema.host ];
}
