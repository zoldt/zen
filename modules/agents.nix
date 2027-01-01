{ inputs, lib, ... }:
{
  # Keep `agents` unfollowed so its `llm-agents` pin continues to hit the
  # numtide binary cache rather than rebuilding against zen's nixpkgs.
  flake-file.inputs.agents.url = "github:zoldt/agents.nix";

  den.aspects.agents = {
    includes = [
      {
        nixos =
          { host, ... }:
          {
            imports = [ inputs.agents.modules.nixos.paseo ];

            # Apply overlays on NixOS only; Home Manager inherits via `useGlobalPkgs = true`.
            nixpkgs.overlays = [ inputs.agents.overlays.default ];

            # Expose derived service endpoint from `den.schema.conf` whole-system vars.
            environment.variables.PASEO_BASE_URL = "https://paseo.${host.base-url}";
          };
      }
      {
        # Keep `options` checks in a separate module without `imports` so
        # NixOS module evaluation cannot hit recursion on `imports`.
        nixos =
          { options, ... }:
          let
            hasExternalSops =
              (inputs ? secrets) && (options ? sops) && (options.sops.defaultSopsFile.isDefined or false);
          in
          lib.optionalAttrs hasExternalSops {
            sops.secrets."paseo-api-token" = {
              owner = "paseo";
            };
          };
      }
    ];

    # `agents.nix` exports named Home Manager modules rather than `.default`.
    provides.to-users.homeManager = {
      imports = [
        inputs.agents.modules.homeManager.ai
        inputs.agents.modules.homeManager.claude
        inputs.agents.modules.homeManager.pi
        inputs.agents.modules.homeManager.paseo
      ];
    };
  };
}
