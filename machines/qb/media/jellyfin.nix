{
  services = {
    jellyfin = {
      enable = true;
      group = "media";
    };

    nginx = {
      upstreams.jellyfin = {
        servers."127.0.0.1:8096" = {};
        extraConfig = "keepalive 4;";
      };

      virtualHosts = {
        "jellyfin.ts.0upti.me" = {
          forceSSL = true;
          useACMEHost = "main";
          kTLS = true;

          locations."/" = {
            proxyPass = "http://jellyfin";
            proxyWebsockets = true;
          };
        };

        "qb.home" = {
          locations."/" = {
            proxyPass = "http://jellyfin";
            proxyWebsockets = true;
          };
        };
      };
    };
  };
}
