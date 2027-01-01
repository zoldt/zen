{ den, inputs, ... }:
let
  diagram = inputs.den-diagram.lib;
  render = diagram.renderers { };
  fleetCapture = den.lib.capture.captureFleet { };
in
{
  flake-file.inputs.den-diagram = {
    url = "github:denful/den-diagram";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  perSystem =
    { pkgs, ... }:
    {
      apps.graph = {
        type = "app";
        program = pkgs.lib.getExe (
          pkgs.writeShellApplication {
            name = "zen-graph";
            text = ''
              cat <<'EOF'
              ## Scope Topology
              ${render.toScopeTopologyMermaid fleetCapture}

              ## Policy Resolution
              ${render.toPolicyResolutionMapMermaid fleetCapture}

              ## Pipe Flow
              ${render.toPipeFlowMermaid fleetCapture}
              EOF
            '';
          }
        );
      };
    };
}
