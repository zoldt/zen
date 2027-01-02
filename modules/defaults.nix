# Fleet-wide defaults, shared scalar variables, and spoke schema/overlay wiring.
{
  lib,
  den,
  agents,
  clusters,
  dev,
  packages,
  secrets,
  ...
}:
{
  den.default = {
    nixos.system.stateVersion = lib.mkDefault "26.11";
    homeManager.home.stateVersion = lib.mkDefault "26.11";

    includes = [
      den.batteries.define-user
      den.batteries.hostname
    ];
  };

  # Shared single-valued variables inherited by every host, user, and home.
  den.schema.conf = {
    options = {
      base-url = lib.mkOption {
        type = lib.types.str;
        default = "trkm.io";
        description = "Base domain for fleet services (<app>.<base-url>).";
      };

      tailnet = lib.mkOption {
        type = lib.types.str;
        default = "bleak-richter.ts.net";
        description = "MagicDNS tailnet domain (<host>.<tailnet>).";
      };
    };

    imports = [
      agents.schema.conf
      dev.schema.conf
      packages.schema.conf
      secrets.schema.conf
    ];
  };

  # Keep "user" alongside "homeManager" so OS user-class routing stays active.
  den.schema.user.classes = lib.mkDefault [
    "user"
    "homeManager"
  ];

  # Only enable shared host pkgs on hosts that actually have Home Manager users.
  den.schema.hm-host.includes = [
    {
      nixos.home-manager = {
        useGlobalPkgs = lib.mkDefault true;
        useUserPackages = lib.mkDefault true;
      };
    }
  ];

  # Apply overlays on NixOS hosts only (shared via useGlobalPkgs = true).
  den.schema.host = {
    imports = [ clusters.schema.host ];
    includes = [
      den.batteries.mutual-provider
      packages.overlay
      agents.overlay
    ];
  };
}
