{
  age.secrets.vaultwarden.file = ../../secrets/vaultwarden.age;

  services = {
    vaultwarden = {
      enable = true;

      dbBackend = "postgresql";

      config = {
        rocketAddress = "0.0.0.0";
        rocketPort = 8881;

        websocketEnabled = true;
        websocketAddress = "0.0.0.0";
        websocketPort = 3012;

        databaseUrl = "postgresql://vaultwarden@/vaultwarden";

        domain = "https://bw.0upti.me";
        signupsAllowed = false;
      };

      environmentFile = "/run/agenix/vaultwarden";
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
          servers."http://localhost:8881" = {};
          extraConfig = "keepalive 16";
        };
        vaultwarden-ws = {
          servers."http://localhost:3012" = {};
          extraConfig = "keepalive 16";
        };
      };
      virtualHosts."bw.0upti.me" = {
        forceSSL = true;
        useACMEHost = "main";

        locations = {
          "/" = {
            proxyPass = "http://vaultwarden";
            extraConfig = ''
              proxy_http_version 1.1;
              proxy_set_header Connection "";
            '';
          };

          "/notifications/hub" = {
            proxyPass = "http://vaultwarden-ws";
            proxyWebsockets = true;
            extraConfig = ''
              proxy_http_version 1.1;
              proxy_set_header Connection "";
            '';
          };

          "/notifications/hub/negotiate" = {
            proxyPass = "http://vaultwarden";
            extraConfig = ''
              proxy_http_version 1.1;
              proxy_set_header Connection "";
            '';
          };
        };
      };
    };
  };

  # make sure we don't crash because postgres isn't ready
  systemd.services.vaultwarden.after = ["postgresql.service"];
}
