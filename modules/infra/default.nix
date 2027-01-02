# Terranix / OpenTofu wiring and host-to-terranix policy collection.
# GitHub Terraform resources live in zoldt/.github; all other stacks live here.
{
  den,
  inputs,
  lib,
  config,
  ...
}:
{
  imports = [ inputs.terranix.flakeModule ];

  flake-file.inputs.terranix = {
    url = "github:terranix/terranix";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  den.classes.terranix = {
    description = "Terranix OpenTofu infrastructure configuration";
  };

  # Collect per-host terranix class modules into flake.terranixModules.<host>.
  den.policies.host-to-terranix =
    { host, ... }:
    [
      (den.lib.policy.instantiate {
        name = "${host.name}-tf";
        class = "terranix";
        instantiate = { modules, ... }: modules;
        intoAttr = [
          "terranixModules"
          host.name
        ];
      })
    ];

  den.schema.host.includes = [ den.policies.host-to-terranix ];

  perSystem =
    { pkgs, ... }:
    {
      # Keep exports under packages.<system>.<stack> (.plan/.apply/.destroy passthru)
      # without colliding with devShells.default or creating redundant apps.
      terranix.exportDevShells = false;
      terranix.exportApps = false;

      terranix.terranixConfigurations = lib.mapAttrs (
        _: modules: {
          inherit modules;
          terraformWrapper.package = pkgs.opentofu;
        }
      ) (lib.filterAttrs (_: modules: modules != [ ]) (config.flake.terranixModules or { }));
    };
}
