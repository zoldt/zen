{
  # Fleet-administration aspect (nh lives here rather than in devShells or
  # flake-level packages, so only admin machines pull it in).
  den.aspects.admin.nixos =
    { pkgs, ... }:
    {
      programs.nh.enable = true;
      environment.systemPackages = [
        pkgs.nix-diff
        pkgs.nix-output-monitor
      ];
    };
}
