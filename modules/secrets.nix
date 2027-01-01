{ inputs, lib, ... }:
{
  # Secrets live in an external flake input (`inputs.secrets`, repo TBD) and are
  # never committed to `zen`. Load `sops-nix` at top-level `imports` when present
  # and wire `defaultSopsFile` only when the external `secrets` input exists.
  den.aspects.secrets.nixos = {
    imports = lib.optionals (inputs ? sops-nix) [
      inputs.sops-nix.nixosModules.sops
    ];
  }
  // lib.optionalAttrs (inputs ? secrets && inputs ? sops-nix) {
    sops.defaultSopsFile = inputs.secrets.defaultSopsFile;
  };
}
