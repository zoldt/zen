# Wire zoldt/agents.nix flake input and Den namespace.
# Leave agents.nix's nixpkgs unfollowed so llm-agents.nix hits the numtide binary cache.
{ inputs, ... }:
{
  flake-file.inputs.agents.url = "github:zoldt/agents.nix";

  imports = [
    (inputs.den.namespace "agents" [ inputs.agents ])
  ];
}
