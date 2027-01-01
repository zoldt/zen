{
  den.aspects.admin.nixos =
    { pkgs, ... }:
    {
      # Keep nh and fleet administration tools on admin hosts rather than repo dev shells.
      programs.nh.enable = true;

      environment.systemPackages = [
        pkgs.nix-diff
        pkgs.nvd
      ];
    };
}
