{ inputs, infra, ... }:
{
  # Private input: kept lazy (never forced at top level) so public outputs
  # such as devShells.nix stay consumable without private-repo access.
  # infra.classes.terranix merges into den.classes automatically on import.
  flake-file.inputs.infra.url = "github:zoldt/infra.nix";

  imports = [ (inputs.den.namespace "infra" [ inputs.infra ]) ];

  den.schema.conf.imports = [ infra.schema.conf ];
}
