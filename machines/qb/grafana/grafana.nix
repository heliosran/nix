{pkgs, ...}: {
  age.secrets.grafana_contact_points = {
    file = ../../../secrets/grafana_contact_points.age;
    owner = "grafana";
  };

  services = {
    grafana = {
      enable = true;

      # FIXME: remove this
      package = pkgs.grafana.overrideAttrs (_: {doCheck = false;});

      settings = {
        server = {
          domain = "grafana.ts.0upti.me";
          http_addr = "127.0.0.1";
          http_port = 2342;
          root_url = "http://grafana.ts.0upti.me/";
        };

        database = {
          type = "postgres";
          user = "grafana";
          host = "/run/postgresql";
        };

        "auth.anonymous" = {
          enabled = true;
          org_role = "Admin";
        };
        auth.disable_login_form = true;

        dashboards.default_home_dashboard_path = "${./dashboards/home.json}";

        feature_toggles.enable = "autoMigrateOldPanels newVizTooltips";
        security.angular_support_enabled = false;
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
              name = "Prometheus";
              type = "prometheus";
              uid = "ZZqQ__rnk";
              access = "proxy";
              url = "http://127.0.0.1:9001/";
            }
            {
              name = "Loki";
              type = "loki";
              uid = "LuXql_rnk";
              access = "proxy";
              url = "http://127.0.0.1:9090/";
            }
            {
              name = "Tempo";
              type = "tempo";
              uid = "YklV3g3nz";
              access = "proxy";
              url = "http://127.0.0.1:9190/";
            }
          ];
        };

        alerting = {
          contactPoints.path = "/run/agenix/grafana_contact_points";
          rules.settings = {
            apiVersion = 1;

            groups = let
              readRule = path: builtins.fromJSON (builtins.readFile path);
              readRules = builtins.map readRule;
            in [
              {
                name = "Home";
                folder = "Alerts";
                interval = "30s";
                rules = readRules [
                  ./rules/co2.json
                ];
              }
              {
                name = "Node";
                folder = "Alerts";
                interval = "30s";
                rules = readRules [
                  ./rules/node_down.json
                  ./rules/unit_down.json
                  ./rules/network_down.json
                  ./rules/scrape_failed.json
                  ./rules/no_logs.json
                ];
              }
            ];
          };
          policies.settings = {
            apiVersion = 1;
            policies = [
              {
                receiver = "Telegram";
                group_by = ["grafana_folder" "alertname"];
              }
            ];
          };
        };
      };
    };

    postgresql = {
      ensureDatabases = ["grafana"];
      ensureUsers = [
        {
          name = "grafana";
          ensureDBOwnership = true;
        }
      ];
    };

    nginx = {
      upstreams.grafana = {
        servers."127.0.0.1:2342" = {};
        extraConfig = "keepalive 4;";
      };

      virtualHosts."grafana.ts.0upti.me".locations."/" = {
        proxyPass = "http://grafana";
        proxyWebsockets = true;
      };
    };
  };
}
