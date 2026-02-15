{
  age.secrets = {
    "grafana/oidc-client-secret" = {
      file = ./secrets/oidc-client-secret.age;
      owner = "grafana";
    };
    "grafana/secret-key" = {
      file = ./secrets/secret-key.age;
      owner = "grafana";
    };
  };

  services = {
    grafana = {
      enable = true;

      settings = {
        server = {
          domain = "grafana.ts.0upti.me";
          http_addr = "127.0.0.1";
          http_port = 2342;
          root_url = "https://grafana.ts.0upti.me/";
        };

        database = {
          type = "postgres";
          user = "grafana";
          host = "/run/postgresql";
        };

        "auth.generic_oauth" = {
          enabled = true;

          name = "Kanidm";
          client_id = "grafana";
          client_secret = "$__file{/run/agenix/grafana/oidc-client-secret}";

          auth_url = "https://auth.0upti.me/ui/oauth2";
          token_url = "https://auth.0upti.me/oauth2/token";
          api_url = "https://auth.0upti.me/oauth2/openid/grafana/userinfo";

          login_attribute_path = "preferred_username";
          scopes = [
            "openid"
            "profile"
            "email"
            "groups"
          ];

          use_pkce = true;
          use_refresh_token = true;
          allow_sign_up = true;
          auto_login = true;
          allow_assign_grafana_admin = true;

          role_attribute_path = "contains(groups[*], 'grafana_admins@auth.0upti.me') && 'GrafanaAdmin' || 'Viewer'";
        };

        dashboards.default_home_dashboard_path = "${./dashboards/home.json}";

        feature_toggles.enable = "autoMigrateOldPanels newVizTooltips";
        security = {
          secret_key = "$__file{/run/agenix/grafana/secret-key}";
          angular_support_enabled = false;
        };
      };

      provision = {
        dashboards.settings = {
          apiVersion = 1;
          providers = [
            {
              name = "default";
              options.path = ./dashboards;
            }
          ];
        };

        datasources.settings = {
          apiVersion = 1;
          datasources = [
            {
              name = "Mimir";
              type = "prometheus";
              uid = "mimir";
              access = "proxy";
              url = "http://127.0.0.1:9000/prometheus";
              isDefault = true;
              jsonData = {
                prometheusType = "Mimir";
                timeInterval = "1m"; # Scrape interval configured in Prometheus
              };
            }
            {
              name = "Loki";
              type = "loki";
              uid = "loki";
              access = "proxy";
              url = "http://127.0.0.1:9090/";
            }
            {
              name = "Tempo";
              type = "tempo";
              uid = "tempo";
              access = "proxy";
              url = "http://127.0.0.1:9190/";
            }
            {
              name = "Mimir Alertmanager";
              type = "alertmanager";
              uid = "mimir-alertmanager";
              access = "proxy";
              url = "http://127.0.0.1:9000/";
              jsonData = {
                handleGrafanaManagedAlerts = true;
                implementation = "mimir";
              };
            }
          ];
        };
      };
    };

    postgresql = {
      ensureDatabases = [ "grafana" ];
      ensureUsers = [
        {
          name = "grafana";
          ensureDBOwnership = true;
        }
      ];
    };

    nginx = {
      upstreams.grafana.servers."127.0.0.1:2342" = { };

      virtualHosts."grafana.ts.0upti.me".locations."/" = {
        proxyPass = "http://grafana";
        proxyWebsockets = true;
      };
    };
  };
}
