{ inputs, ... }:
{
  imports = [
    # Guard core bootstrap modules so initial `write-flake` works before flake.nix exists.
    (inputs.flake-file.flakeModules.dendritic or { })
    (inputs.den.flakeModules.dendritic or { })

    # Spoke Den namespaces and flakeModules (empty-attrset stubs allow immediate wiring).
    inputs.infra.flakeModules.terranix
    (inputs.den.namespace "infra" [ inputs.infra ])
    (inputs.den.namespace "clusters" [ inputs.clusters ])
    (inputs.den.namespace "agents" [ inputs.agents ])
    (inputs.den.namespace "dev" [ inputs.dev ])
    (inputs.den.namespace "packages" [ inputs.packages ])
    (inputs.den.namespace "secrets" [ inputs.secrets ])
  ];

  flake-file = {
    description = "Trent's Nix fleet configuration built on Den";

    inputs = {
      nixpkgs.url = "https://channels.nixos.org/nixos-unstable/nixexprs.tar.zst";
      den.url = "github:denful/den";
      flake-file.url = "github:vic/flake-file";

      home-manager = {
        url = "github:nix-community/home-manager";
        inputs.nixpkgs.follows = "nixpkgs";
      };

      # Spoke domain flakes consumed via Den namespaces (`flake.denful.<ns>`).
      infra = {
        url = "github:zoldt/infra.nix";
        inputs.nixpkgs.follows = "nixpkgs";
      };
      clusters = {
        url = "github:zoldt/clusters.nix";
        inputs.nixpkgs.follows = "nixpkgs";
      };
      # Leave agents.nix's llm-agents nixpkgs unfollowed to hit the numtide binary cache.
      agents.url = "github:zoldt/agents.nix";
      dev = {
        url = "github:zoldt/dev.nix";
        inputs.nixpkgs.follows = "nixpkgs";
      };
      packages = {
        url = "github:zoldt/packages.nix";
        inputs.nixpkgs.follows = "nixpkgs";
      };
      secrets = {
        url = "github:zoldt/secrets.nix";
        inputs.nixpkgs.follows = "nixpkgs";
      };
    };
  };

  # Official RFC 166 nixfmt via nixfmt-tree (flake-file.formatter keeps its pkgs.nixfmt default).
  perSystem =
    { pkgs, ... }:
    {
      formatter = pkgs.nixfmt-tree;
    };
}
