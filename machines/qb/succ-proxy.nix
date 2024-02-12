{
  services.nginx.virtualHosts."succ.ts.0upti.me".locations."/" = {
    proxyPass = "http://succ.home";
    proxyWebsockets = true;
  };
}
