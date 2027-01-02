# Stub OpenTofu stack so packages.<system>.stub (.plan/.apply/.destroy)
# validates the terranix pipeline before real provider stacks are added.
{
  perSystem =
    { pkgs, ... }:
    {
      terranix.terranixConfigurations.stub = {
        terraformWrapper.package = pkgs.opentofu;
        modules = [
          {
            terraform.required_version = ">= 1.6";
          }
        ];
      };
    };
}
