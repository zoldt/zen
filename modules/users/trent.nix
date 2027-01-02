# Trent's shared host user account, standalone home, and personal aspects.
{
  den,
  agents,
  dev,
  secrets,
  ...
}:
let
  ageKeyCommand = "rbw get age-master";
in
{
  den.users.trent = {
    hosts = [ "zephyr" ];
    secrets = {
      inherit ageKeyCommand;
    };
  };

  den.homes.x86_64-linux.trent = {
    secrets = {
      inherit ageKeyCommand;
    };
  };

  den.aspects.trent = {
    includes = [
      den.batteries.primary-user
      secrets.sops
      dev.nvim
      agents.rules
      agents.skills
      agents.mcp
      agents.omp
    ];

    user = {
      description = "Trent Maetzold";
      extraGroups = [ "docker" ];
      openssh.authorizedKeys.keys = [
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIMZMIGNBlZ+VX528eFfwCmEuN4oQCigRA+FPwADzixds trent@muninn"
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAII6sEj9jzEpu4Cbko4lLq54i16hM4RyIFmaIM5uZ2RH8 trent@huginn"
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIIb8eWQl7Ck6RqwqRWZWGWcIEoz+7RjaOaQM/h0PrM7q heeler"
      ];
    };

    homeManager = {
      programs.rbw.settings.email = "trent@maetzold.co";
    };
  };
}
