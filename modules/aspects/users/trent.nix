{ den, ... }:
{
  den.aspects.trent = {
    includes = [
      den.batteries.primary-user
      (den.batteries.user-shell "fish")
    ];

    user = {
      description = "Trent";
      extraGroups = [
        "docker"
        "libvirtd"
      ];
    };

    homeManager =
      { pkgs, ... }:
      {
        home.packages = with pkgs; [
          fd
          htop
          ripgrep
        ];
      };

    # Hook for user-contributed host settings delivered via `mutual-provider`.
    provides.to-hosts.nixos = { };
  };
}
