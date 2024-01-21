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

  systemd.services.nginx = {
    after = ["network-online.target"];
    wants = ["network-online.target"];
  };
}
