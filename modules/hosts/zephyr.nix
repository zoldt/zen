{
  clusters,
  den,
  lib,
  packages,
  secrets,
  ...
}:
{
  den.hosts.x86_64-linux.zephyr = { };

  den.aspects.zephyr = {
    includes = [
      den.aspects.admin
      clusters.main-vm
      packages.overlay
      secrets.sops
    ];

    # TODO: replace placeholder boot/filesystem config with real hardware config before deploying.
    nixos = {
      boot.loader.grub.enable = lib.mkDefault false;
      fileSystems."/" = {
        device = lib.mkDefault "/dev/fake";
        fsType = lib.mkDefault "auto";
      };
    };
  };
}
