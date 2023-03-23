{
  services = {
    changedetection-io = {
      enable = true;
      port = 5000;
    };
  };

  # refuses to stop correctly
  systemd.services."changedetection-io".serviceConfig.TimeoutStopSec = 2;

  services.nginx.virtualHosts."cd.ts.0upti.me" = {
    forceSSL = true;
    useACMEHost = "main";
    kTLS = true;

    locations."/".proxyPass = "http://localhost:5000/";
  };
}
