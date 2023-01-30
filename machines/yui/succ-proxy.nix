{
  services.nginx.virtualHosts."succ.ts.0upti.me" = {
    forceSSL = true;
    useACMEHost = "main";
    http3 = true;
    kTLS = true;

    locations."/" = {
      proxyPass = "http://succ.home/";
      proxyWebsockets = true;
    };
  };
}
