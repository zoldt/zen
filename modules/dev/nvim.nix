{ inputs, ... }:
{
  flake-file.inputs.nvim.url = "github:zoldt/nvim.nix";

  imports = [ (inputs.den.namespace "nvim" [ inputs.nvim ]) ];
}
