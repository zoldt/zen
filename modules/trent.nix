{ den, ... }:
{
  den.aspects.trent = {
    includes = [
      den.batteries.primary-user
      (den.batteries.user-shell "fish")
    ];

    user.description = "Trent";

    homeManager =
      { pkgs, ... }:
      {
        programs.home-manager.enable = true;

        home.packages = [
          pkgs.htop
          pkgs.ripgrep
        ];
      };
  };
}
