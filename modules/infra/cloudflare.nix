# Stub standalone Cloudflare DNS stack (resources added once migrated).
{
  perSystem =
    { pkgs, ... }:
    {
      terranix.terranixConfigurations.cloudflare = {
        terraformWrapper.package = pkgs.opentofu;
        modules = [
          {
            terraform.required_providers.cloudflare = {
              source = "cloudflare/cloudflare";
              version = "~> 5.0";
            };
          }
        ];
      };
    };
}
