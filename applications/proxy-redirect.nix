{
  services.nginx.virtualHosts."0uptime.club" = {
    forceSSL = true;
    useACMEHost = "main";

    locations = {
      "/" = {
        return = "301 https://0upti.me/proxy";
      };
    };
  };
}