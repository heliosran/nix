{
  age.secrets.vaultwarden = {
    file = ../../secrets/vaultwarden.age;
    owner = "vaultwarden";
  };

  services = {
    vaultwarden = {
      enable = true;

      dbBackend = "postgresql";

      environmentFile = "/run/agenix/vaultwarden";

      config = {
        rocketAddress = "127.0.0.1";
        rocketPort = 8881;

        databaseUrl = "postgresql://vaultwarden@/vaultwarden";

        domain = "https://bw.0upti.me";
        signupsAllowed = false;

        pushEnabled = true;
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
      };
      virtualHosts."bw.0upti.me" = {
        forceSSL = true;
        useACMEHost = "main";
        kTLS = true;

        locations."/" = {
          proxyPass = "http://vaultwarden";
          proxyWebsockets = true;
        };
      };
    };
  };

  # make sure we don't crash because postgres isn't ready
  systemd.services.vaultwarden.after = ["postgresql.service"];
}
