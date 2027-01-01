{ inputs, lib, ... }:
{
  flake-file.inputs.packages = {
    url = "github:zoldt/packages.nix";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  # Interim consumption of `zoldt/packages.nix` until refactored to Den aspects:
  # apply its overlay in `nixos` (shared with Home Manager via `useGlobalPkgs`)
  # and import its exported NixOS / Home Manager modules in the matching classes.
  den.aspects.zoldt-packages = {
    nixos = {
      nixpkgs.overlays = [ inputs.packages.overlays.default ];
      # Replace `default` with the specific exported modules from `packages.nix`
      # as needed (e.g. `inputs.packages.nixosModules.<module>`).
      imports = lib.optional (
        (inputs.packages.nixosModules or { }) ? default
      ) inputs.packages.nixosModules.default;
    };

    provides.to-users.homeManager = {
      imports = lib.optional (
        (inputs.packages.homeModules or { }) ? default
      ) inputs.packages.homeModules.default;
    };
  };
}
