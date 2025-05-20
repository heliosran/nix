{
  services = {
    opencloud = {
      enable = true;
      stateDir = "/media/Opencloud";

      environment = {
        OC_URL = "https://opencloud.ts.0upti.me";
        OC_OIDC_ISSUER = "https://auth.0upti.me/oauth2/openid/opencloud";
        OC_OIDC_CLIENT_ID = "opencloud";
        OC_EXCLUDE_RUN_SERVICES = "idp";
        PROXY_TLS = "false";
      };

      settings = {
        proxy = {
          auto_provision_accounts = true;
          auto_provision_claims.groups = "not-a-real-claim";
          oidc.rewrite_well_known = true;
          role_assignment = {
            driver = "oidc";
            oidc_role_mapper = {
              role_claim = "groups";
              role_mapping = [
                {
                  role_name = "admin";
                  claim_value = "oc_admins@auth.0upti.me";
                }
                {
                  role_name = "user";
                  claim_value = "oc_users@auth.0upti.me";
                }
                {
                  role_name = "guest";
                  claim_value = "oc_guests@auth.0upti.me";
                }
              ];
            };
          };
          csp_config_file_location = "/etc/opencloud/csp.yaml";
        };
        csp = {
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
        };
        graph.api = {
          graph_assign_default_user_role = false;
          graph_username_match = "none";
        };
        web.web.config.oidc.scope = "openid profile email groups";
      };
    };

    nginx = {
      upstreams.opencloud.servers."127.0.0.1:9200" = { };

      virtualHosts."opencloud.ts.0upti.me".locations."/" = {
        proxyPass = "http://opencloud";
        proxyWebsockets = true;
      };
    };
  };
}
