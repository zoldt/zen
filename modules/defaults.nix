{ den, lib, ... }:
{
  den.default.nixos.system.stateVersion = lib.mkDefault "26.11";
  den.default.homeManager.home.stateVersion = lib.mkDefault "26.11";

  # Share the host package set (and host-level overlays) with Home Manager
  # instead of duplicating nixpkgs.overlays inside homeManager.
  den.default.nixos.home-manager.useGlobalPkgs = lib.mkDefault true;

  den.default.includes = [
    den.batteries.define-user
    den.batteries.hostname
  ];

  # Keep "user" alongside "homeManager" so OS user options stay active.
  den.schema.user.classes = lib.mkDefault [
    "user"
    "homeManager"
  ];

  # Accept provides.to-hosts / provides.<host> modules from host users.
  den.schema.host.includes = [ den.batteries.mutual-provider ];

  # Whole-system scalar variables inherited by every host, user, and home.
  den.schema.conf.options = {
    base-url = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      description = "Base domain shared across the fleet.";
    };
    tailnet = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      description = "Tailnet MagicDNS domain shared across the fleet.";
    };
  };
}
