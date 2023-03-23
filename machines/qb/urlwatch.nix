{pkgs, ...}: {
  systemd = {
    services.urlwatch = {
      description = "Watch URLs for changes";
      wantedBy = ["multi-user.target"];
      after = ["network-online.target"];
      serviceConfig = {
        Type = "oneshot";
        User = "k900";
        ExecStart = "${pkgs.urlwatch}/bin/urlwatch";
      };
    };

    timers.urlwatch = {
      description = "Watch URLs for changes";
      wantedBy = ["timers.target"];
      timerConfig.OnCalendar = "*:0/15";
    };
  };

  environment.systemPackages = [pkgs.urlwatch];
}
