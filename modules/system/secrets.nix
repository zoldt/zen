# Thin Den namespace wiring for zoldt/secrets.nix (sole owner of sops-nix).
{ inputs, secrets, ... }:
{
  imports = [ (inputs.den.namespace "secrets" [ inputs.secrets ]) ];

  flake-file.inputs.secrets = {
    url = "github:zoldt/secrets.nix";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  den.schema.conf.imports = [ secrets.schema.conf ];
}
