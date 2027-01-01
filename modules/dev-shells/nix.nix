{
  perSystem =
    { config, pkgs, ... }:
    {
      devShells = {
        nix = pkgs.mkShell {
          packages = [
            pkgs.alejandra
            pkgs.nixd
          ];
        };
        default = config.devShells.nix;
      };
    };
}
