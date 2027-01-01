{
  agents,
  clusters,
  den,
  dev,
  infra,
  lib,
  packages,
  secrets,
  ...
}:
{
  # Import spoke schema modules explicitly (Den merges classes automatically, not schemas).
  den.schema.conf.imports = [
    infra.schema.conf
    agents.schema.conf
    dev.schema.conf
    packages.schema.conf
    secrets.schema.conf
  ];

  # Shared single-valued fleet globals inherited by every host, user, and home.
  den.schema.conf.options = {
    base-url = lib.mkOption {
      type = lib.types.str;
      default = "example.invalid"; # TODO: set Trent's real base domain
      description = "Base domain shared across fleet hosts and services.";
    };

    tailnet = lib.mkOption {
      type = lib.types.str;
      default = "tailnet.ts.net"; # TODO: set Trent's real MagicDNS tailnet domain
      description = "Tailscale MagicDNS domain for the fleet tailnet.";
    };
  };

  den.schema.host.imports = [ clusters.schema.host ];
  den.schema.host.includes = [
    # Allow user aspects' provides.to-hosts / provides.<host> to reach hosted NixOS configs.
    den.batteries.mutual-provider
    # Share the host's pkgs (and host-level overlays) with Home Manager when HM is active.
    (
      { host, ... }:
      lib.optionalAttrs host.home-manager.enable {
        nixos = {
          home-manager.useGlobalPkgs = lib.mkDefault true;
          home-manager.useUserPackages = lib.mkDefault true;
        };
      }
    )
  ];

  # Keep "user" alongside "homeManager" so OS user attributes remain active.
  den.schema.user.classes = lib.mkDefault [
    "user"
    "homeManager"
  ];

  den.default = {
    includes = [
      den.batteries.hostname
      den.batteries.define-user
    ];
    nixos.system.stateVersion = lib.mkDefault "26.11";
    homeManager.home.stateVersion = lib.mkDefault "26.11";
  };
}
