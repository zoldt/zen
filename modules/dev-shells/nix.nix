# Repo dev shell inheriting zoldt/dev.nix (nvim, nixd, nixfmt, nixfmt-tree)
# plus OpenTofu for modules/infra/; nh lives in modules/system/admin.nix.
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
