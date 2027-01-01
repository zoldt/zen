{
  # Reusable workstation terminal/dev environment spanning NixOS and Home Manager.
  # Included at host scope, so user-level config routes through `provides.to-users.homeManager`.
  den.aspects.terminal-dev = {
    nixos =
      { pkgs, ... }:
      {
        programs.fish.enable = true;
        programs.git.enable = true;

        environment.systemPackages = [
          pkgs.fd
          pkgs.jq
          pkgs.tree
        ];
      };

    provides.to-users.homeManager = {
      programs.fish.enable = true;

      programs.direnv = {
        enable = true;
        nix-direnv.enable = true;
      };

      programs.git = {
        enable = true;
        settings = {
          init.defaultBranch = "main";
          pull.rebase = true;
        };
      };
    };
  };
}
