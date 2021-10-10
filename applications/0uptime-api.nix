{ zero-uptime-api, ... }:
{
  imports = [ zero-uptime-api.nixosModule ];

  services.zero-uptime-api = {
    enable = true;
    listenAddress = "0.0.0.0:8000";
  };

  services.nginx.virtualHosts."api.0upti.me" = {
    forceSSL = true;
    useACMEHost = "main";

    locations = {
      "/" = {
        proxyPass = "http://localhost:8000";
      };
    };
  };
}
