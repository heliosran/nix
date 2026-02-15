{ inputs, ... }:
{
  imports = [ inputs.chinatsu.nixosModules.default ];

  age.secrets."chinatsu-enroller/config".file = ./secrets/config.age;

  services = {
    chinatsu = {
      enableEnroller = true;
      configFile = "/run/agenix/chinatsu-enroller/config";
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
