{ den, lib, ... }:
{
  den.default = {
    nixos = {
      system.stateVersion = lib.mkDefault "25.11";
      # Share host overlays and nixpkgs configuration with hosted Home Manager users.
      home-manager.useGlobalPkgs = lib.mkDefault true;
      home-manager.useUserPackages = lib.mkDefault true;
    };

    homeManager.home.stateVersion = lib.mkDefault "25.11";

    includes = [
      den.batteries.define-user
      den.batteries.hostname
    ];
  };

  # Include both user (OS account) and homeManager by default so hosted users
  # get Home Manager enabled without dropping the user class.
  den.schema.user.classes = lib.mkDefault [
    "user"
    "homeManager"
  ];

  # Allow users to send host-level settings via provides.to-hosts / provides.<host>.
  den.schema.host.includes = [ den.batteries.mutual-provider ];
}
