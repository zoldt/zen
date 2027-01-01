{ inputs, secrets, ... }:
{
  # Private input: kept lazy; zen never imports sops-nix or sets sops.*
  # directly, delegating entity unlock options and wiring to secrets.nix.
  flake-file.inputs.secrets.url = "github:zoldt/secrets.nix";

  imports = [ (inputs.den.namespace "secrets" [ inputs.secrets ]) ];

  den.schema.conf.imports = [ secrets.schema.conf ];
}
