{ lib, ... }:
{
  # Single-valued whole-system variables declared on `den.schema.conf` are
  # inherited by every host, user, and home (e.g. `host.base-url`).
  den.schema.conf = {
    options.base-url = lib.mkOption {
      type = lib.types.str;
      default = "example.test";
      description = "Base domain used for services and endpoints across the fleet.";
    };

    options.tailnet = lib.mkOption {
      type = lib.types.str;
      default = "example.ts.net";
      description = "MagicDNS suffix for the tailnet.";
    };
  };
}
