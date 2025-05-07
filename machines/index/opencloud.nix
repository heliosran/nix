{ pkgs, ... }:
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
        OC_EXCLUDE_RUN_SERVICES = "idp";
        GRAPH_ASSIGN_DEFAULT_USER_ROLE = "false";
        GRAPH_USERNAME_MATCH = "none";
        PROXY_TLS = "false";
        PROXY_OIDC_REWRITE_WELLKNOWN = "true";
        PROXY_AUTOPROVISION_ACCOUNTS = "true";
        PROXY_ROLE_ASSIGNMENT_DRIVER = "oidc";
        PROXY_ROLE_ASSIGNMENT_OIDC_CLAIM = "groups";
        PROXY_CSP_CONFIG_FILE_LOCATION = builtins.toString (
          pkgs.writers.writeYAML "csp.yaml" {
            directives = {
              child-src = [
                "'self'"
              ];
              connect-src = [
                "'self'"
                "blob:"
                "https://auth.0upti.me/"
                "https://raw.githubusercontent.com/opencloud-eu/awesome-apps/"
              ];
              default-src = [
                "'none'"
              ];
              font-src = [
                "'self'"
              ];
              frame-ancestors = [
                "'self'"
              ];
              frame-src = [
                "'self'"
                "blob:"
                "https://embed.diagrams.net/"
              ];
              img-src = [
                "'self'"
                "data:"
                "blob:"
                "https://raw.githubusercontent.com/opencloud-eu/awesome-apps/"
              ];
              manifest-src = [
                "'self'"
              ];
              media-src = [
                "'self'"
              ];
              object-src = [
                "'self'"
                "blob:"
              ];
              script-src = [
                "'self'"
                "'unsafe-inline'"
              ];
              style-src = [
                "'self'"
                "'unsafe-inline'"
              ];
            };
          }
        );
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
