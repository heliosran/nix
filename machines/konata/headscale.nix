{ pkgs, ... }:
{
  services = {
    headscale = {
      enable = true;

      settings = {
        listen_addr = "127.0.0.1:8085";
        server_url = "https://ts.0upti.me/";

        db_type = "postgres";
        db_host = "/run/postgresql";
        db_name = "headscale";
        db_user = "headscale";

        dns_config = {
          base_domain = "ts.0upti.me";
          override_local_dns = true;

          extra_records = [
            {
              name = "prometheus.ts.0upti.me";
              type = "A";
              value = "100.64.0.4";
            }
            {
              name = "grafana.ts.0upti.me";
              type = "A";
              value = "100.64.0.4";
            }
            {
              name = "fluidd.ts.0upti.me";
              type = "A";
              value = "100.64.0.3";
            }
            {
              name = "go2rtc.ts.0upti.me";
              type = "A";
              value = "100.64.0.3";
            }
            {
              name = "succ.ts.0upti.me";
              type = "A";
              value = "100.64.0.4";
            }
            {
              name = "hass.ts.0upti.me";
              type = "A";
              value = "100.64.0.4";
            }
            {
              name = "jellyfin.ts.0upti.me";
              type = "A";
              value = "100.64.0.4";
            }
            {
              name = "qbt.ts.0upti.me";
              type = "A";
              value = "100.64.0.4";
            }
            {
              name = "paperless.ts.0upti.me";
              type = "A";
              value = "100.64.0.4";
            }
            {
              name = "prowlarr.ts.0upti.me";
              type = "A";
              value = "100.64.0.4";
            }
            {
              name = "sonarr.ts.0upti.me";
              type = "A";
              value = "100.64.0.4";
            }
            {
              name = "radarr.ts.0upti.me";
              type = "A";
              value = "100.64.0.4";
            }
            {
              name = "bazarr.ts.0upti.me";
              type = "A";
              value = "100.64.0.4";
            }
            {
              name = "lidarr.ts.0upti.me";
              type = "A";
              value = "100.64.0.4";
            }
          ];
        };

        ip_prefixes = [
          "100.64.0.0/10"
          "fd7a:115c:a1e0::/48"
        ];
        metrics_listen_addr = "0.0.0.0:9092";
      };
    };

    tailscale.enable = true;

    postgresql = {
      ensureDatabases = [ "headscale" ];
      ensureUsers = [
        {
          name = "headscale";
          ensureDBOwnership = true;
        }
      ];
    };

    nginx = {
      upstreams.headscale = {
        servers."127.0.0.1:8085" = { };
        extraConfig = "keepalive 16;";
      };

      virtualHosts."ts.0upti.me".locations."/" = {
        proxyPass = "http://headscale";
        proxyWebsockets = true;
      };
    };
  };

  networking.firewall.interfaces.tailscale0.allowedTCPPorts = [ 9092 ];

  environment.systemPackages = [ pkgs.headscale ];
}
