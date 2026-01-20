{ inputs, ... }:
{
  imports = [ inputs.chinatsu.nixosModules.default ];

  age.secrets.chinatsu.file = ../../secrets/chinatsu-enroller.age;

  services = {
    chinatsu = {
      enableEnroller = true;
      configFile = "/run/agenix/chinatsu";
    };
  };

  systemd = {
    services.chinatsu-enroller.after = [ "tailscale.service" ];
    timers.chinatsu-enroller = {
      description = "Sync enrolled devices";
      wantedBy = [ "timers.target" ];
      timerConfig.OnUnitActiveSec = "5min";
    };
  };
}
