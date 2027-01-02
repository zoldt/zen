# User trent: claims hosts via den.users.trent.hosts, co-locates standalone
# home configuration, and enables dev and agent user aspects.
{
  agents,
  den,
  dev,
  ...
}:
{
  den.users.trent = {
    hosts = [ "zephyr" ];
    secrets.ageKeyCommand = "rbw get age-master";
  };

  den.homes.x86_64-linux.trent = { };

  den.aspects.trent = {
    includes = [
      den.batteries.define-user
      den.batteries.primary-user
      (den.batteries.user-shell "fish")
      dev.nvim
      agents.rules
      agents.skills
      agents.mcp
      agents.omp
    ];

    homeManager =
      { ... }:
      {
        agents = {
          rules.defaults.enable = true;
          mcp.servers.context7.url = "https://mcp.context7.com/mcp";
        };
      };
  };
}
