{
  services = {
    opencloud = {
      enable = true;
      stateDir = "/media/Opencloud";
      configDir = "/media/Opencloud/config";

      environment = {
        OC_URL = "https://opencloud.ts.0upti.me";
        OC_OIDC_ISSUER = "https://auth.0upti.me/oauth2/openid/opencloud";
        OC_OIDC_CLIENT_ID = "opencloud";
        WEB_OIDC_SCOPE = "openid profile email groups";
      };
    };

    nginx = {
      upstreams.opencloud.servers."127.0.0.1:9200" = { };

      virtualHosts."opencloud.ts.0upti.me".locations."/" = {
        proxyPass = "http://opencloud";
        proxyWebsockets = true;
        extraConfig = ''
          add_header Access-Control-Allow-Origin auth.0upti.me;
        '';
      };
    };
  };
}
