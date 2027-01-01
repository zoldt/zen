{
  den,
  lib,
  inputs,
  ...
}:
let
  diagram = inputs.den-diagram.lib;
  render = diagram.renderers { };

  # Evaluated lazily so pure diagram inspection never forces unrelated outputs.
  fleetCapture = den.lib.capture.captureFleet { };

  hosts = lib.concatMap builtins.attrValues (builtins.attrValues den.hosts);

  hostViews =
    host:
    let
      g = diagram.projectScope {
        inherit fleetCapture;
        kind = "host";
        inherit (host) name;
        direction = "TD";
      };
    in
    {
      "${host.name}-summary" = diagram.text.hostSummary {
        graph = g;
        inherit fleetCapture;
      };
      "${host.name}-aspects" = render.toMermaid (diagram.graph.aspectsOnly g);
    };
in
{
  flake-file.inputs.den-diagram.url = "github:denful/den-diagram";

  flake.diagrams =
    {
      summary = diagram.text.fleetSummary fleetCapture;
      scope-topology = render.toScopeTopologyMermaid fleetCapture;
      policy-resolution = render.toPolicyResolutionMapMermaid fleetCapture;
      pipe-flow = render.toPipeFlowMermaid fleetCapture;
    }
    // lib.mergeAttrsList (map hostViews hosts);
}
