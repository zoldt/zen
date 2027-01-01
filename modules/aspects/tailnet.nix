{ lib, ... }:
let
  # Den attributes resolve to a list of emitted values (host overrides first,
  # then den.default). Take the highest-precedence value.
  firstOr = fallback: vals: if vals == [ ] then fallback else lib.head vals;
in
{
  # Tailscale client + MagicDNS search domain + whole-system URL/tailnet vars,
  # paired with sops-nix secret consumption when `secrets` and an external
  # secrets source (`sops.defaultSopsFile`) are configured on the host.
  den.aspects.tailnet = {
    nixos =
      {
        config,
        options,
        base-url,
        tailnet,
        ...
      }:
      let
        baseDomain = firstOr "example.test" base-url;
        tailnetDomain = firstOr "example.ts.net" tailnet;
        hasSopsFile = (options ? sops) && (config.sops.defaultSopsFile != null);
      in
      lib.mkMerge [
        {
          services.tailscale.enable = true;
          networking.firewall.trustedInterfaces = [ "tailscale0" ];
          networking.search = [ tailnetDomain ];

          environment.variables = {
            ZEN_BASE_URL = baseDomain;
            ZEN_TAILNET = tailnetDomain;
          };
        }
        # Only declare sops.secrets when `sops-nix` is loaded and an external
        # sops file is wired, avoiding missing-file errors while the secrets
        # repo is TBD.
        (lib.optionalAttrs (options ? sops) {
          sops.secrets = lib.mkIf hasSopsFile {
            "tailscale-auth-key" = { };
          };
          services.tailscale.authKeyFile = lib.mkIf hasSopsFile config.sops.secrets."tailscale-auth-key".path;
        })
      ];

    provides.to-users.homeManager =
      {
        base-url,
        tailnet,
        ...
      }:
      let
        baseDomain = firstOr "example.test" base-url;
        tailnetDomain = firstOr "example.ts.net" tailnet;
      in
      {
        home.sessionVariables = {
          ZEN_BASE_URL = baseDomain;
          ZEN_TAILNET = tailnetDomain;
        };

        programs.ssh = {
          enable = true;
          matchBlocks."*.${tailnetDomain}".extraOptions = {
            ForwardAgent = "no";
          };
        };
      };
  };
}
