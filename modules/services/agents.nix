{ inputs, agents, ... }:
{
  # Keep agents.nix's llm-agents nixpkgs unfollowed so builds hit the numtide
  # binary cache instead of rebuilding from zen's nixpkgs.
  flake-file.inputs.agents.url = "github:zoldt/agents.nix";

  imports = [ (inputs.den.namespace "agents" [ inputs.agents ]) ];

  den.schema.conf.imports = [ agents.schema.conf ];

  # Apply overlays.default on NixOS only; home-manager.useGlobalPkgs shares
  # the host package set with hosted users.
  den.default.nixos.nixpkgs.overlays = [ inputs.agents.overlays.default ];
}
