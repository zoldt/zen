# Pure system-independent config graph outputs via den.lib.capture + den-diagram.
{
  den,
  inputs,
  lib,
  ...
}:
let
  diagram = inputs.den-diagram.lib;
  render = diagram.renderers { };

  fleetCapture = den.lib.capture.captureFleet { };
  hosts = lib.concatMap builtins.attrValues (builtins.attrValues den.hosts);

  hostDiagrams =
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

  flake.diagrams = {
    summary = diagram.text.fleetSummary fleetCapture;
    scope-topology = render.toScopeTopologyMermaid fleetCapture;
    policy-resolution = render.toPolicyResolutionMapMermaid fleetCapture;
    pipe-flow = render.toPipeFlowMermaid fleetCapture;
  }
  // lib.mergeAttrsList (map hostDiagrams hosts);
}
