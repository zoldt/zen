{ den, lib, ... }:
{
  den.default = {
    includes = [
      den.batteries.define-user
      den.batteries.hostname
      den.batteries.inputs'
    ];

    nixos = {
      system.stateVersion = lib.mkDefault "26.11";
      # Share the host package set and overlays with Home Manager; do not
      # duplicate nixpkgs.overlays inside homeManager modules.
      home-manager.useGlobalPkgs = true;
      home-manager.useUserPackages = true;
    };

    homeManager.home.stateVersion = lib.mkDefault "26.11";
  };

  # Keep "user" alongside "homeManager" so OS-level `user` class config
  # (e.g., groups, login shell, user packages) is not dropped.
  den.schema.user.classes = lib.mkDefault [
    "user"
    "homeManager"
  ];

  # Explicitly opt hosts into user-to-host `provides.to-hosts` / `provides.<host>`
  # rather than relying on Den's pre-2027 transition defaults.
  den.schema.host.includes = [ den.batteries.mutual-provider ];
}
