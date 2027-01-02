# Repo dev shell inheriting zoldt/dev.nix (nvim, nixd, nixfmt, nixfmt-tree) plus opentofu.
{ inputs, ... }:
{
  perSystem =
    {
      config,
      pkgs,
      system,
      ...
    }:
    {
      devShells.nix = pkgs.mkShell {
        inputsFrom = [ inputs.dev.devShells.${system}.nix ];
        packages = [ pkgs.opentofu ];
      };

      devShells.default = config.devShells.nix;
    };
}
