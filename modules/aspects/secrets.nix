{ inputs, lib, ... }:
{
  flake-file.inputs.sops-nix = {
    url = "github:Mic92/sops-nix";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  # Secrets live in an external secrets repository (TBD) and are never committed
  # to `zen`. Once that repo exists, add it under `flake-file.inputs.secrets`
  # (e.g. `secrets.url = "git+ssh://..."`), and `sops.defaultSopsFile` below
  # wires automatically without touching any host or service aspects.
  den.aspects.secrets.nixos =
    { host, ... }:
    lib.mkMerge [
      {
        imports = [ inputs.sops-nix.nixosModules.sops ];

        # Host age key derived from the machine's SSH host key; never in git.
        sops.age.sshKeyPaths = [ "/etc/ssh/ssh_host_ed25519_key" ];
      }
      (lib.optionalAttrs (inputs ? secrets) {
        sops.defaultSopsFile = inputs.secrets + "/hosts/${host.name}.yaml";
      })
    ];
}
