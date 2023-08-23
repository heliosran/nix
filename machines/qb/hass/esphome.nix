{
  services = {
    esphome.enable = true;

    nginx = {
      upstreams.esphome = {
        servers."127.0.0.1:6052" = {};
        extraConfig = "keepalive 4;";
      };

      virtualHosts."esphome.ts.0upti.me" = {
        forceSSL = true;
        useACMEHost = "main";
        kTLS = true;

        locations."/" = {
          proxyPass = "http://esphome";
          proxyWebsockets = true;
        };
      };
    };
  };
}
