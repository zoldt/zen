# Sample desktop workstation wired to admin, clusters, secrets, and server-side agents.
{
  den,
  agents,
  clusters,
  secrets,
  ...
}:
{
  den.hosts.x86_64-linux.zephyr = {
    description = "Sample desktop workstation";
    secrets.sshKeyPaths = [ "/etc/ssh/ssh_host_ed25519_key" ];
  };

  den.aspects.zephyr = {
    includes = [
      den.aspects.admin
      clusters.main-vm
      secrets.sops
      agents.paseo
    ];

    nixos =
      { config, ... }:
      {
        # Placeholder boot/disk config — replace with disko + facter before deploying.
        boot.loader.systemd-boot.enable = true;
        fileSystems."/" = {
          device = "/dev/disk/by-label/nixos";
          fsType = "ext4";
        };

        services.openssh.enable = true;

        # Wire Paseo API token from secrets.nix into backend-agnostic agents.paseo.
        secrets.entries.paseo-api-token.owner = "paseo";
        agents.paseo = {
          enable = true;
          apiToken.file = config.secrets.entries.paseo-api-token.path;
        };
      };
  };
}
