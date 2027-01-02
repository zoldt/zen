# Thin Den namespace wiring for zoldt/dev.nix (portable nvf Neovim + schema).
{ inputs, dev, ... }:
{
  imports = [ (inputs.den.namespace "dev" [ inputs.dev ]) ];

  flake-file.inputs.dev = {
    url = "github:zoldt/dev.nix";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  den.schema.conf.imports = [ dev.schema.conf ];
}
