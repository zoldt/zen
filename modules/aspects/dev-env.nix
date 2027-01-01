{
  # Reusable developer/terminal environment spanning NixOS and Home Manager.
  # Include on a host: `nixos` configures host-level prerequisites and
  # `provides.to-users.homeManager` configures each user's shell, direnv, and git.
  den.aspects.dev-env = {
    nixos =
      { pkgs, ... }:
      {
        programs.fish.enable = true;
        programs.git.enable = true;
        environment.systemPackages = with pkgs; [
          direnv
          git
        ];
      };

    provides.to-users.homeManager = {
      programs.fish = {
        enable = true;
        interactiveShellInit = ''
          set -g fish_greeting ""
        '';
      };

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
