{
  perSystem =
    { pkgs, ... }:
    {
      devShells.default = pkgs.mkShell {
        packages = [
          pkgs.alejandra
          pkgs.nh
          pkgs.nixd
        ];
      };

      formatter = pkgs.alejandra;
    };
}
