{ inputs, ... }:
{
  imports = [ inputs.zero-uptime-api.nixosModules.default ];

  age.secrets.zero-uptime-api = {
    file = ../../secrets/zero-uptime-api.age;
    owner = "zero-uptime-api";
  };

  services = {
    zero-uptime-api = {
      enable = true;
      settings = {
        listen = "127.0.0.1:8000";
        meet = {
          livekit_host = "http://localhost:7880/";
          livekit_api_key = "meet";
          rooms = {
            "aaa-aaaa-aaa" = "General";
            "bbb-bbbb-bbb" = "Deep Rock Galactic";
            "ddd-nnnn-ddd" = "Tabletop & role playing";
          };
        };
      };
      environmentFile = "/run/agenix/zero-uptime-api";
    };

    zero-uptime-exporter = {
      enable = true;
      listenAddress = "127.0.0.1:9006";
      databaseUrl = "postgres:///chinatsu?user=chinatsu&host=/run/postgresql";
    };

    nginx = {
      upstreams.api.servers."127.0.0.1:8000" = { };

      virtualHosts."api.0upti.me" = {
        locations."/".proxyPass = "http://api";

        extraConfig = ''
          proxy_buffer_size 256k;
          proxy_buffers 8 256k;
        '';
      };
    };
  };

  environment.etc."alloy/api.alloy".text = ''
    scrape_url "zero_uptime_api" {
      name = "zero-uptime-api"
      url  = "localhost:9006"
    }
  '';
}
