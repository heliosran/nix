{pkgs, ...}: {
  services = {
    matrix-synapse = {
      enable = true;
      withJemalloc = true;

      # FIXME: remove when nixpkgs switches to 3.11
      package = pkgs.matrix-synapse.override {python3 = pkgs.python311;};

      settings = {
        server_name = "0upti.me";
        enable_metrics = true;

        # perf?
        presence.enabled = false;

        listeners = [
          {
            port = 8008;
            bind_addresses = ["127.0.0.1"];
            type = "http";
            tls = false;
            x_forwarded = true;
            resources = [
              {
                names = ["client" "federation"];
                compress = false;
              }
            ];
          }
          {
            port = 9008;
            bind_addresses = ["0.0.0.0"];
            type = "http";
            tls = false;
            resources = [
              {
                names = ["metrics"];
                compress = false;
              }
            ];
          }
        ];

        media_retention.remote_media_lifetime = "3d";
        experimental_features = {
          msc2654_enabled = true; # unread counts
          msc2815_enabled = true; # let mods see redacted events
          msc3266_enabled = true; # room summary API
          msc3773_enabled = true; # thread notifications
          msc3952_intentional_mentions = true;
          msc3958_supress_edit_notifs = true;
        };
      };
    };

    postgresql = {
      # this actually needs to be created manually with the right collation settings...
      # CREATE DATABASE "matrix-synapse" TEMPLATE=template0 LC_COLLATE="C" LC_CTYPE="C";
      ensureDatabases = ["matrix-synapse"];
      ensureUsers = [
        {
          name = "matrix-synapse";
          ensurePermissions."DATABASE \"matrix-synapse\"" = "ALL PRIVILEGES";
        }
      ];
    };

    nginx = {
      upstreams.synapse = {
        servers."127.0.0.1:8008" = {};
        extraConfig = "keepalive 16;";
      };

      virtualHosts = {
        "0upti.me" = {
          locations."= /.well-known/matrix/server".extraConfig = ''
            add_header Content-Type application/json;
            add_header Access-Control-Allow-Origin *;
            return 200 '{"m.server": "matrix.0upti.me:443"}';
          '';
          locations."= /.well-known/matrix/client".extraConfig = ''
            add_header Content-Type application/json;
            add_header Access-Control-Allow-Origin *;
            return 200 '{"m.homeserver": {"base_url": "https://matrix.0upti.me/"}, "m.identity_server": {"base_url": "https://matrix.org/"}}';
          '';
        };

        "matrix.0upti.me" = {
          forceSSL = true;
          useACMEHost = "main";
          kTLS = true;

          locations."/" = {
            proxyPass = "http://synapse";
            extraConfig = ''
              proxy_http_version 1.1;
              proxy_set_header Connection "";
            '';
          };
        };
      };
    };
  };

  environment.systemPackages = [pkgs.matrix-synapse-tools.synadm];

  networking.firewall.interfaces.tailscale0.allowedTCPPorts = [9008];
}
