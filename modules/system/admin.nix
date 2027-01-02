# Fleet-administration aspect (nh + NixOS deployment tools) included only on
# machines where Trent builds and switches fleet hosts.
{
  den.aspects.admin = {
    description = "Fleet-administration tools (nh and NixOS deployment helpers)";

    nixos =
      { pkgs, ... }:
      {
        programs.nh.enable = true;

        environment.systemPackages = with pkgs; [
          nix-diff
          nix-output-monitor
        ];
      };
  };
}
