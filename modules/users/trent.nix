{
  den,
  agents,
  nvim,
  ...
}:
{
  # Users claim their hosts from the user side; co-locate standalone home here
  # so host and standalone home evaluations share den.aspects.trent.
  den.users.trent.hosts = [ "zephyr" ];
  den.homes.x86_64-linux.trent = { };

  den.aspects.trent = {
    includes = [
      den.batteries.primary-user
      agents.omp
      nvim.default
    ];
  };
}
