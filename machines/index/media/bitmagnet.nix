{
  services = {
    bitmagnet = {
      enable = true;
      openFirewall = true;
    };

    nginx = {
      upstreams.bitmagnet.servers."127.0.0.1:3333" = { };

      virtualHosts."bitmagnet.ts.0upti.me".locations."/" = {
        proxyPass = "http://bitmagnet";
        proxyWebsockets = true;
      };
    };
  };
}
