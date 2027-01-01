{
  agents,
  den,
  dev,
  ...
}:
{
  # Claim managed NixOS hosts from the user registry rather than listing users per host.
  den.users.trent.hosts = [ "zephyr" ];

  # Co-locate standalone Home Manager configuration with the user definition.
  den.homes.x86_64-linux.trent = { };

  den.aspects.trent = {
    includes = [
      den.batteries.primary-user
      agents.omp
      dev.nvim
    ];
  };
}
