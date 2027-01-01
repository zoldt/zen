{
  den,
  lib,
  clusters,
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

    # Placeholder boot/root filesystem so nixosConfigurations.zephyr evaluates
    # before hardware and disko modules are added.
    nixos = {
      boot.loader.grub.enable = lib.mkDefault false;
      fileSystems."/" = lib.mkDefault {
        device = "/dev/fake";
        fsType = "auto";
      };
    };
  };
}
