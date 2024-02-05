{
  services = {
    paperless = {
      enable = true;
      settings = {
        PAPERLESS_URL = "https://paperless.ts.0upti.me";
        PAPERLESS_AUTO_LOGIN_USERNAME = "admin";
        PAPERLESS_OCR_LANGUAGE = "rus+eng";
      };
    };

    nginx = {
      upstreams.paperless = {
        servers."127.0.0.1:28981" = {};
        extraConfig = "keepalive 4;";
      };

      virtualHosts = {
        "paperless.ts.0upti.me" = {
          forceSSL = true;
          useACMEHost = "main";
          kTLS = true;

          locations."/" = {
            proxyPass = "http://paperless";
            proxyWebsockets = true;
          };
        };
      };
    };
  };
}
