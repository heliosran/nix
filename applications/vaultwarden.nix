let
  secrets = import (../secrets.nix);
in
{
  services.vaultwarden = {
    enable = true;

    dbBackend = "postgresql";

    config = {
      rocketAddress = "0.0.0.0";
      rocketPort = 8881;

      websocketEnabled = true;
      websocketAddress = "0.0.0.0";
      websocketPort = 3012;

      databaseUrl = "postgresql://bitwarden_rs@/bitwarden_rs";

      domain = "https://bw.0upti.me";
      signupsAllowed = false;
      adminToken = secrets.vaultwarden.token;
    };
  };

  services.postgresql = {
    ensureDatabases = [ "bitwarden_rs" ];
    ensureUsers = [
      {
        name = "bitwarden_rs";
        ensurePermissions = {
          "DATABASE bitwarden_rs" = "ALL PRIVILEGES";
        };
      }
    ];
  };

  # make sure we don't crash because postgres isn't ready
  systemd.services.vaultwarden.after = [ "postgresql.service" ];

  services.nginx.virtualHosts."bw.0upti.me" = {
    forceSSL = true;
    useACMEHost = "main";

    locations = {
      "/" = {
        proxyPass = "http://localhost:8881";
      };

      "/notifications/hub" = {
        proxyPass = "http://localhost:3012";
        proxyWebsockets = true;
      };

      "/notifications/hub/negotiate" = {
        proxyPass = "http://localhost:8881";
      };
    };
  };
}
