# Wire zoldt/dev.nix flake input and Den namespace.
{ inputs, ... }:
{
  flake-file.inputs.dev.url = "github:zoldt/dev.nix";

  imports = [
    (inputs.den.namespace "dev" [ inputs.dev ])
  ];
}
