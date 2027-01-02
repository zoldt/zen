# DO-NOT-EDIT. This file was auto-generated using github:denful/flake-file.
# Use `nix run .#write-flake` to regenerate it.
{
  description = "Trent's Nix configuration (zen)";

  outputs = inputs: inputs.flake-parts.lib.mkFlake { inherit inputs; } (inputs.import-tree ./modules);

  inputs = {
    agents.url = "github:zoldt/agents.nix";
    clusters = {
      url = "github:zoldt/clusters.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    den.url = "github:denful/den";
    den-diagram.url = "github:denful/den-diagram";
    dev = {
      url = "github:zoldt/dev.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    flake-file.url = "github:denful/flake-file";
    flake-parts.url = "github:hercules-ci/flake-parts";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    import-tree.url = "github:denful/import-tree";
    nixpkgs.url = "https://channels.nixos.org/nixos-unstable/nixexprs.tar.zst";
    packages = {
      url = "github:zoldt/packages.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    secrets = {
      url = "github:zoldt/secrets.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    terranix = {
      url = "github:terranix/terranix";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.flake-parts.follows = "flake-parts";
      inputs.import-tree.follows = "import-tree";
    };
  };
}
