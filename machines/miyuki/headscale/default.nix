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
      name = "${value}.i.0upti.me";
      type = "A";
      value = name;
    };

  toRecords =
    x:
    lib.pipe x [
      lib.attrsToList
      (map unfoldAttrs)
      lib.flatten
      (map renderService)
    ];

  services = {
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
      "z2m"
    ];

    # index
    "100.64.0.14" = [
      "index-auth"

      # Media
      "jellyfin"

      # Ahoy
      "qui"
      "prowlarr"
      "sonarr"
      "radarr"
      "lidarr"
      "bazarr"
      "bitmagnet"

      # Doc storage
      "paperless"

      # Sync
      "opencloud"
    ];
  };

  toSplitConfig =
    x:
    lib.pipe x [
      builtins.attrValues
      lib.flatten
      (map (x: {
        name = "${x}.i.0upti.me";
        value = "100.100.100.100";
      }))
      lib.listToAttrs
    ];
in
{
  age.secrets."headscale/oidc-client-secret" = {
    file = ./secrets/oidc-client-secret.age;
    owner = "headscale";
  };

  services = {
    headscale = {
      enable = true;

      settings = {
        server_url = "https://ts.0upti.me/";
        listen_addr = "127.0.0.1:8085";
        metrics_listen_addr = "0.0.0.0:9092";

        prefixes = {
          v6 = "fd7a:115c:a1e0::/48";
          v4 = "100.64.0.0/10";
        };

        database = {
          type = "postgres";
          postgres = {
            host = "/run/postgresql";
            name = "headscale";
            user = "headscale";
          };
        };

        dns = {
          override_local_dns = false;
          base_domain = "nodes.ts.0upti.me";

          # workaround tailscale split DNS nonsense
          nameservers.split = toSplitConfig services;

          extra_records = toRecords services;
        };

        oidc = {
          expiry = 0; # do not auto expire nodes
          only_start_if_oidc_is_available = true;
          issuer = "https://auth.0upti.me/oauth2/openid/headscale";
          client_id = "headscale";
          client_secret_path = "/run/agenix/headscale/oidc-client-secret";
          scope = [
            "openid"
            "profile"
            "email"
          ];
          pkce.enabled = true;
        };

        derp.server = {
          enabled = true;
          region_code = "de";
          region_name = "0upti.me";
          stun_listen_addr = "0.0.0.0:3479";
          ipv4 = "152.53.250.14";
          ipv6 = "2a0a:4cc0:c0:a7d3::1";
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

  systemd.services.headscale.after = [
    "kanidm.service"
    "nginx.service"
  ];

  networking.firewall.allowedUDPPorts = [ 3479 ];

  environment = {
    systemPackages = [ pkgs.headscale ];
    etc."alloy/headscale.alloy".text = ''
      scrape_local "headscale" {
        name = "headscale"
        port = 9092
      }
    '';
  };
}
