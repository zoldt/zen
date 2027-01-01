{
  perSystem =
    {
      config,
      inputs',
      pkgs,
      ...
    }:
    {
      # Inherit zoldt/dev.nix's nix shell (nvim, nixd, nixfmt, nixfmt-tree) without nh.
      devShells.nix = pkgs.mkShell {
        inputsFrom = [ inputs'.dev.devShells.nix ];
      };

      devShells.default = config.devShells.nix;
    };
}
