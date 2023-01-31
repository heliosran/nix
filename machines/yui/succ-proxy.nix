{
  services.nginx.virtualHosts."succ.ts.0upti.me" = {
    forceSSL = true;
    useACMEHost = "main";
    kTLS = true;

    locations."/" = {
      proxyPass = "http://succ.home/";
      proxyWebsockets = true;
    };
  };
}
