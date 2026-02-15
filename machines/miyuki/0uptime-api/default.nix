{ inputs, ... }:
{
  imports = [ inputs.zero-uptime-api.nixosModules.default ];

  age.secrets."0uptime-api/livekit-api-key" = {
    file = ./secrets/livekit-api-key.age;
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
          rooms = [
            {
              name = "General";
              meet_slug = "aaa-aaaa-aaa";
              livekit_id = "aa380d38-8b07-42d8-8603-7097647b136b";
            }
            {
              name = "Deep Rock Galactic";
              meet_slug = "bbb-bbbb-bbb";
              livekit_id = "94bb0750-e363-4abd-8968-13ad1ead9a7d";
            }
            {
              name = "Tabletop & role playing";
              meet_slug = "ddd-nnnn-ddd";
              livekit_id = "a4c31b0d-8186-4e71-b683-553287021962";
            }
          ];
        };
      };
      environmentFile = "/run/agenix/0uptime-api/livekit-api-key";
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
    scrape_local "zero_uptime_api" {
      name = "zero-uptime-api"
      port = 9006
    }
  '';
}
