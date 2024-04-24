{
  services = {
    paperless = {
      enable = true;
      settings = {
        PAPERLESS_URL = "https://paperless.ts.0upti.me";
        # FIXME: https://docs.paperless-ngx.com/advanced_usage/#openid-connect-and-social-authentication
        PAPERLESS_AUTO_LOGIN_USERNAME = "admin";
        PAPERLESS_OCR_LANGUAGE = "rus+eng";
      };
    };

    nginx = {
      upstreams.paperless = {
        servers."127.0.0.1:28981" = { };
        extraConfig = "keepalive 4;";
      };

      virtualHosts."paperless.ts.0upti.me".locations."/" = {
        proxyPass = "http://paperless";
        proxyWebsockets = true;
      };
    };
  };
}
