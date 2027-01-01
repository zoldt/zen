{ inputs, lib, ... }:
{
  flake-file.inputs.agents = {
    url = "github:zoldt/agents.nix";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  # Interim consumption of `zoldt/agents.nix` until moved to standalone
  # runnable wrappers + Den aspects (keeping mutable auth/session state in $HOME).
  den.aspects.zoldt-agents = {
    nixos = {
      # Applied on the host because `home-manager.useGlobalPkgs = true`.
      nixpkgs.overlays = [ inputs.agents.overlays.default ];
      imports = lib.optional (
        ((inputs.agents.modules or { }).nixos or { }) ? default
      ) inputs.agents.modules.nixos.default;
    };

    provides.to-users.homeManager = {
      imports = lib.optional (
        ((inputs.agents.modules or { }).homeManager or { }) ? default
      ) inputs.agents.modules.homeManager.default;
    };
  };
}
