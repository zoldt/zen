# Terranix / OpenTofu wiring following Den's terranix-demo pattern.
# GitHub provider resources live in zoldt/.github; all other stacks live here.
{
  config,
  den,
  inputs,
  lib,
  ...
}:
{
  imports = [ inputs.terranix.flakeModule ];

  flake-file.inputs.terranix = {
    url = "github:terranix/terranix";
    inputs.nixpkgs.follows = "nixpkgs";
    inputs.flake-parts.follows = "flake-parts";
    inputs.import-tree.follows = "import-tree";
  };

  den.classes.terranix = {
    description = "Terranix OpenTofu modules collected from Den host aspects";
  };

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
      # Avoid colliding with devShells.default or creating redundant apps.<name>;
      # stacks expose packages.<system>.<stack> with .plan/.apply/.destroy passthru.
      terranix = {
        exportDevShells = false;
        exportApps = false;
        terranixConfigurations = lib.mapAttrs (_: modules: {
          inherit modules;
          terraformWrapper.package = pkgs.opentofu;
        }) (lib.filterAttrs (_: modules: modules != [ ]) (config.flake.terranixModules or { }));
      };
    };
}
