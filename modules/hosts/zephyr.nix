# Sample desktop host zephyr wired to admin, clusters, secrets, and agents.paseo.
{
  agents,
  clusters,
  den,
  secrets,
  ...
}:
{
  den.hosts.x86_64-linux.zephyr = {
    secrets.sshKeyPaths = [ "/etc/ssh/ssh_host_ed25519_key" ];
  };

  den.aspects.zephyr = {
    includes = [
      den.aspects.admin
      clusters.main-vm
      agents.paseo
      secrets.sops
    ];

    nixos =
      { config, ... }:
      {
        # Placeholder boot/filesystem config until hardware and disko modules are added.
        boot.loader.systemd-boot.enable = true;
        fileSystems."/" = {
          device = "/dev/disk/by-label/nixos";
          fsType = "ext4";
        };

        secrets.entries.paseo-api-token = {
          owner = "paseo";
          mode = "0400";
        };

        agents.paseo.apiTokenFile = config.secrets.entries.paseo-api-token.path;
      };
  };
}
