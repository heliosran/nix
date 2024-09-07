{ inputs, ... }:
{
  imports = [ inputs.grapevine.nixosModules.default ];

  services = {
    grapevine = {
      enable = true;
      settings = {
        listen = [
          {
            type = "tcp";
            address = "127.0.0.1";
            port = 6167;
          }
        ];
        server_name = "0upti.me";
        database.backend = "rocksdb";
        conduit_compat = true;

        observability = {
          traces = {
            enable = true;
            endpoint = "http://qb:4319/";
          };
          metrics.enable = true;
        };
      };
    };

    nginx = {
      upstreams.grapevine.servers."127.0.0.1:6167" = { };

      virtualHosts = {
        "matrix.0upti.me".locations."/" = {
          proxyPass = "http://grapevine";
          extraConfig = ''
            proxy_hide_header Access-Control-Allow-Origin;
            add_header Access-Control-Allow-Origin *;
          '';
        };

        "0upti.me".locations = {
          "= /.well-known/matrix/server".extraConfig = ''
            add_header Content-Type application/json;
            add_header Access-Control-Allow-Origin *;
            return 200 '{"m.server": "matrix.0upti.me:443"}';
          '';
          "= /.well-known/matrix/client".extraConfig = ''
            add_header Content-Type application/json;
            add_header Access-Control-Allow-Origin *;
            return 200 '{"m.homeserver": {"base_url": "https://matrix.0upti.me/"}, "m.identity_server": {"base_url": "https://matrix.org/"}, "org.matrix.msc3575.proxy": {"url": "https://matrix.0upti.me"}}';
          '';
        };
      };
    };

    grafana-agent.settings.metrics.configs = [
      {
        name = "grapevine";
        scrape_configs = [
          {
            job_name = "grapevine";
            static_configs = [ { targets = [ "127.0.0.1:6167" ]; } ];
          }
        ];
      }
    ];
  };
}
