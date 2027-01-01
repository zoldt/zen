{ den, ... }:
{
  den.aspects.zephyr = {
    includes = [
      den.aspects.terminal-dev
      den.aspects.tailnet-domain
      den.aspects.custom-packages
      den.aspects.agents
      den.aspects.clusters.provides.microvm
      den.aspects.secrets
    ];

    nixos = {
      # TODO: Replace placeholder boot/filesystem config with generated
      # hardware-configuration.nix or disko layout before deploying to hardware.
      boot.loader.systemd-boot.enable = true;
      boot.loader.efi.canTouchEfiVariables = true;
      fileSystems."/" = {
        device = "/dev/disk/by-label/nixos";
        fsType = "ext4";
      };

      networking.networkmanager.enable = true;
      nix.settings.experimental-features = [
        "nix-command"
        "flakes"
      ];
    };
  };
}
