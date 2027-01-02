# Wire zoldt/secrets.nix flake input and Den namespace.
# secrets.nix is the sole owner of sops-nix; zen wires .path into service modules.
{ inputs, ... }:
{
  flake-file.inputs.secrets.url = "github:zoldt/secrets.nix";

  imports = [
    (inputs.den.namespace "secrets" [ inputs.secrets ])
  ];
}
