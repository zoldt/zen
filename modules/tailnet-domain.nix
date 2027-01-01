{ inputs, lib, ... }:
{
  # Consumes shared whole-system variables (`host.base-url`, `host.tailnet` from
  # `den.schema.conf`) and configures Tailscale + domain environment variables.
  den.aspects.tailnet-domain = {
    includes = [
      {
        nixos =
          { host, ... }:
          {
            services.tailscale.enable = true;

            networking.search = [
              host.tailnet
              host.base-url
            ];

            environment.variables = {
              ZOLDT_BASE_URL = host.base-url;
              ZOLDT_TAILNET = host.tailnet;
              ZOLDT_HOST_FQDN = "${host.name}.${host.tailnet}";
            };
          };
      }
      {
        # Secrets live in the external `secrets` repo, never in `zen`.
        # Gate on `inputs ? secrets` and `options.sops.defaultSopsFile.isDefined`
        # rather than evaluating `config.sops.defaultSopsFile != null`.
        nixos =
          {
            config,
            options,
            ...
          }:
          let
            hasExternalSops =
              (inputs ? secrets) && (options ? sops) && (options.sops.defaultSopsFile.isDefined or false);
          in
          lib.optionalAttrs hasExternalSops {
            sops.secrets."tailscale-auth-key" = { };
            services.tailscale.authKeyFile = config.sops.secrets."tailscale-auth-key".path;
          };
      }
    ];

    provides.to-users.homeManager =
      { host, ... }:
      {
        home.sessionVariables = {
          ZOLDT_BASE_URL = host.base-url;
          ZOLDT_TAILNET = host.tailnet;
          ZOLDT_HOST_FQDN = "${host.name}.${host.tailnet}";
        };
      };
  };
}
