# Fleet administration aspect (nh and Nix build inspection tools).
{
  den.aspects.admin.nixos =
    { pkgs, ... }:
    {
      programs.nh = {
        enable = true;
        clean = {
          enable = true;
          extraArgs = "--keep 5 --keep-since 14d";
        };
      };

      environment.systemPackages = [
        pkgs.nix-output-monitor
        pkgs.nvd
        pkgs.nix-tree
        pkgs.nix-diff
      ];
    };
}
