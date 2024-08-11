{ lib, pkgs, ... }:
let
  unfoldAttrs =
    { name, value }:
    map (v: {
      inherit name;
      value = v;
    }) value;
  renderService =
    { name, value }:
    {
      name = "${value}.ts.0upti.me";
      type = "A";
      value = name;
    };
  mapServices =
    x:
    lib.pipe x [
      lib.attrsToList
      (map unfoldAttrs)
      lib.flatten
      (map renderService)
    ];
in
{
  age.secrets.headscale_client_secret = {
    file = ../../secrets/headscale_client_secret.age;
    owner = "headscale";
  };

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

        ip_prefixes = [
          "100.64.0.0/10"
          "fd7a:115c:a1e0::/48"
        ];

        dns_config = {
          base_domain = "ts.0upti.me";
          override_local_dns = true;

          extra_records = mapServices {
            # morgana
            "100.64.0.3" = [
              "morgana-auth"
              "fluidd"
              "go2rtc"
            ];

            # qb
            "100.64.0.4" = [
              "qb-auth"

              # Monitoring
              "grafana"
              "loki"
              "mimir"

              # Home stuff
              "hass"
              "succ"
            ];

            # index
            "100.64.0.14" = [
              "index-auth"

              # Media
              "jellyfin"

              # Ahoy
              "bt"
              "prowlarr"
              "sonarr"
              "radarr"
              "lidarr"
              "bazarr"

              # Doc storage
              "paperless"
            ];
          };
        };

        metrics_listen_addr = "0.0.0.0:9092";

        oidc = {
          only_start_if_oidc_is_available = true;
          issuer = "https://auth.0upti.me/oauth2/openid/headscale";
          client_id = "headscale";
          client_secret_path = "/run/agenix/headscale_client_secret";
          scope = [
            "openid"
            "profile"
            "email"
          ];
          strip_email_domain = true;
        };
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
      upstreams.headscale.servers."127.0.0.1:8085" = { };

      virtualHosts."ts.0upti.me".locations."/" = {
        proxyPass = "http://headscale";
        proxyWebsockets = true;
      };
    };
  };

  systemd.services.headscale.after = [ "kanidm.service" ];

  networking.firewall.interfaces.tailscale0.allowedTCPPorts = [ 9092 ];

  environment.systemPackages = [ pkgs.headscale ];
}
