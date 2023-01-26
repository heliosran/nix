{
  services.nginx.virtualHosts."succ.ts.0upti.me" = {
    forceSSL = true;
    useACMEHost = "main";

    locations."/" = {
      proxyPass = "http://succ.home/";
      proxyWebsockets = true;
    };
  };
}
