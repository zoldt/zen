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

  hostGraph =
    host:
    diagram.projectScope {
      inherit fleetCapture;
      kind = "host";
      inherit (host) name;
      direction = "TD";
    };

  hostGraphs = builtins.listToAttrs (
    map (host: {
      inherit (host) name;
      value = hostGraph host;
    }) hosts
  );

  hostViews =
    host:
    let
      g = hostGraphs.${host.name};
    in
    {
      "${host.name}-summary" = diagram.text.hostSummary {
        graph = g;
        inherit fleetCapture;
      };
      "${host.name}-aspects" = render.toMermaid (diagram.graph.aspectsOnly g);
      "${host.name}-json" = render.toJSON g;
    };
in
{
  # Declare flake.diagrams on flake-parts' closed `flake` option with lazy string values.
  options.flake.diagrams = lib.mkOption {
    type = lib.types.lazyAttrsOf lib.types.str;
    default = { };
    description = "Pure system-independent den-diagram outputs for fleet inspection.";
  };

  config = {
    flake-file.inputs.den-diagram.url = "github:denful/den-diagram";

    flake.diagrams = {
      summary = diagram.text.fleetSummary fleetCapture;
      scope-topology = render.toScopeTopologyMermaid fleetCapture;
      policy-resolution = render.toPolicyResolutionMapMermaid fleetCapture;
      pipe-flow = render.toPipeFlowMermaid fleetCapture;
      fleet-json = diagram.fleetGraph.toJSON {
        inherit fleetCapture hostGraphs;
      };
    }
    // lib.mergeAttrsList (map hostViews hosts);
  };
}
