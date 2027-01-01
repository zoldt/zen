{ inputs, lib, ... }:
{
  flake-file.inputs.clusters.url = "github:zoldt/clusters.nix";

  # `zoldt/clusters.nix` provides bare-metal k3s and MicroVM-wrapped cluster
  # modules. Exact exported attribute names are not yet documented in `zen`, so
  # imports are guarded until confirmed against `clusters.nix`.
  den.aspects.clusters = {
    provides.microvm.nixos = {
      imports = lib.optional (
        inputs.clusters ? nixosModules && inputs.clusters.nixosModules ? microvm
      ) inputs.clusters.nixosModules.microvm;
    };

    provides.bare-metal.nixos = {
      imports = lib.optional (
        inputs.clusters ? nixosModules && inputs.clusters.nixosModules ? k3s
      ) inputs.clusters.nixosModules.k3s;
    };
  };
}
