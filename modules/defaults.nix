# Fleet-wide defaults, user/host schemas, and shared whole-system scalar vars.
{ den, lib, ... }:
{
  den.default = {
    nixos = {
      system.stateVersion = lib.mkDefault "26.11";
      # Share the host's nixpkgs and overlays with Home Manager users.
      home-manager.useGlobalPkgs = lib.mkDefault true;
    };
    homeManager.home.stateVersion = lib.mkDefault "26.11";
  };

  # Keep "user" alongside "homeManager" so enabling Home Manager does not drop
  # OS-level user account configuration.
  den.schema.user.classes = lib.mkDefault [
    "user"
    "homeManager"
  ];

  # Opt hosts into mutual-provider (for user provides.to-hosts) and automatic
  # networking.hostName from entity names.
  den.schema.host.includes = [
    den.batteries.mutual-provider
    den.batteries.hostname
  ];

  # Single-valued whole-system variables inherited by every host, user, and home.
  den.schema.conf =
    { lib, ... }:
    {
      options = {
        base-url = lib.mkOption {
          type = lib.types.str;
          default = "trkm.io";
          description = "Base domain under which fleet services are named (<app>.<base-url>).";
        };

        tailnet = lib.mkOption {
          type = lib.types.str;
          default = "bleak-richter.ts.net";
          description = "Tailscale MagicDNS domain for reaching hosts (<host>.<tailnet>).";
        };
      };
    };
}
