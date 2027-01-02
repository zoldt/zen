# Pure system-independent config graph and Markdown summary outputs via den-diagram.
{
  den,
  lib,
  inputs,
  ...
}:
let
  diagram = inputs.den-diagram.lib;
  fleetCapture = den.lib.capture.captureFleet { };
  hosts = lib.concatMap builtins.attrValues (builtins.attrValues den.hosts);

  hostGraphs = lib.listToAttrs (
    map (host: {
      name = host.name;
      value = diagram.projectScope {
        inherit fleetCapture;
        kind = "host";
        inherit (host) name;
      };
    }) hosts
  );

  hostDiagrams =
    host:
    let
      graph = hostGraphs.${host.name};
    in
    {
      "${host.name}-summary" = diagram.text.hostSummary {
        inherit graph fleetCapture;
      };
      "${host.name}-aspects" = diagram.toMermaid graph;
      "${host.name}-json" = diagram.toJSON graph;
    };
in
{
  flake-file.inputs.den-diagram = {
    url = "github:denful/den-diagram";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  flake.diagrams = {
    summary = diagram.text.fleetSummary fleetCapture;
    scope-topology = diagram.toScopeTopologyMermaid fleetCapture;
    policy-resolution = diagram.toPolicyResolutionMapMermaid fleetCapture;
    pipe-flow = diagram.toPipeFlowMermaid fleetCapture;
    fleet-json = diagram.fleetGraph.toJSON {
      inherit fleetCapture hostGraphs;
    };
  }
  // lib.mergeAttrsList (map hostDiagrams hosts);
}
