{ lib, ... }:
{
  # Whole-system variables modeled as Den attributes so any aspect in host, user,
  # or home scope can read them without coupling directly to a globals module.
  den.attributes.base-url = {
    description = "Base domain for service endpoints across the fleet";
    type = lib.types.str;
  };

  den.attributes.tailnet = {
    description = "Tailscale MagicDNS domain for the tailnet";
    type = lib.types.str;
  };

  den.default = {
    base-url = "example.test";
    tailnet = "example.ts.net";
  };
}
