{ inputs, lib, ... }:
{
  flake-file.inputs.clusters = {
    url = "github:zoldt/clusters.nix";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  # Cluster deployment modes exported by `zoldt/clusters.nix`:
  # - `zoldt-clusters.bare-metal` for physical k3s nodes
  # - `zoldt-clusters.microvm` for running the virtualized cluster on a workstation
  den.aspects.zoldt-clusters = {
    bare-metal.nixos =
      { base-url, ... }:
      let
        domain = if base-url == [ ] then "example.test" else lib.head base-url;
      in
      {
        imports = lib.optional (
          (inputs.clusters.nixosModules or { }) ? bare-metal
        ) inputs.clusters.nixosModules.bare-metal;

        # Expose the fleet base domain for cluster ingress/Argo wiring.
        environment.variables.ZEN_CLUSTER_DOMAIN = domain;
      };

    microvm.nixos =
      { base-url, ... }:
      let
        domain = if base-url == [ ] then "example.test" else lib.head base-url;
      in
      {
        imports = lib.optional (
          (inputs.clusters.nixosModules or { }) ? microvm
        ) inputs.clusters.nixosModules.microvm;

        environment.variables.ZEN_CLUSTER_DOMAIN = domain;
      };
  };
}
