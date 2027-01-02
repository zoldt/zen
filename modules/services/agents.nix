# Thin Den namespace wiring for zoldt/agents.nix (harnesses, rules, skills,
# MCP servers, and server-side agent services).
{ inputs, agents, ... }:
{
  imports = [ (inputs.den.namespace "agents" [ inputs.agents ]) ];

  # Keep agents.nix's nixpkgs/llm-agents unfollowed so AI tool packages hit the
  # numtide binary cache.
  flake-file.inputs.agents.url = "github:zoldt/agents.nix";

  den.schema.conf.imports = [ agents.schema.conf ];

  # Apply agents overlay on NixOS only (shared with Home Manager via useGlobalPkgs).
  den.default.nixos.nixpkgs.overlays = [ inputs.agents.overlays.default ];
}
