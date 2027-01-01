{ den, ... }:
{
  den.aspects.zephyr = {
    includes = [
      den.aspects.dev-env
      den.aspects.secrets
      den.aspects.tailnet
      den.aspects.zoldt-packages
      den.aspects.zoldt-agents
      den.aspects.zoldt-clusters.microvm
    ];

    nixos = {
      boot.loader.systemd-boot.enable = true;
      boot.loader.efi.canTouchEfiVariables = true;

      networking.networkmanager.enable = true;
      services.openssh.enable = true;

      # TODO: replace with disko or generated hardware-configuration.nix
      # before deploying to physical hardware.
      fileSystems."/" = {
        device = "/dev/disk/by-label/nixos";
        fsType = "ext4";
      };
    };
  };
}
