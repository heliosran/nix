{
  services = {
    vaultwarden = {
      enable = true;

      dbBackend = "postgresql";

      config = {
        rocketAddress = "127.0.0.1";
        rocketPort = 8881;

        websocketEnabled = true;
        websocketAddress = "127.0.0.1";
        websocketPort = 3012;

        databaseUrl = "postgresql://vaultwarden@/vaultwarden";

        domain = "https://bw.0upti.me";
        signupsAllowed = false;

        adminToken = "$argon2id$v=19$m=65540,t=3,p=4$PeWUrIvbcfehEQDpQOLX+IpjA52E5ylIiIGeKobYbjE$fCq+36koSJQ4vfAiGNEhQXI03wFuopjefv5gRQE+Jm0";
      };
    };

    postgresql = {
      ensureDatabases = ["vaultwarden"];
      ensureUsers = [
        {
          name = "vaultwarden";
          ensurePermissions."DATABASE vaultwarden" = "ALL PRIVILEGES";
        }
      ];
    };
    nginx = {
      upstreams = {
        vaultwarden = {
          servers."127.0.0.1:8881" = {};
          extraConfig = "keepalive 16;";
        };
        vaultwarden-ws = {
          servers."127.0.0.1:3012" = {};
          extraConfig = "keepalive 16;";
        };
      };
      virtualHosts."bw.0upti.me" = {
        forceSSL = true;
        useACMEHost = "main";
        kTLS = true;

        locations = {
          "/".proxyPass = "http://vaultwarden";

          "/notifications/hub" = {
            proxyPass = "http://vaultwarden-ws";
            proxyWebsockets = true;
          };

          "/notifications/hub/negotiate".proxyPass = "http://vaultwarden";
        };
      };
    };
  };

  # make sure we don't crash because postgres isn't ready
  systemd.services.vaultwarden.after = ["postgresql.service"];
}
