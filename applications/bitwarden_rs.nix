let
  secrets = import (../secrets.nix);
in
{
  services.bitwarden_rs = {
    enable = true;
    
    dbBackend = "postgresql";

    config = {
      rocketAddress = "127.0.0.1";
      rocketPort = 8881;
      
      websocketEnabled = true;
      websocketAddress = "127.0.0.1";
      websocketPort = 3012;

      databaseUrl = "postgresql://bitwarden_rs@/bitwarden_rs";

      domain = "https://bw.0upti.me";
      signupsAllowed = false;
      adminToken = secrets.bitwarden_rs.token;
    };
  };

  services.postgresql = {
    ensureDatabases = ["bitwarden_rs"];
    ensureUsers = [
      {
        name = "bitwarden_rs";
        ensurePermissions = {
          "DATABASE bitwarden_rs" = "ALL PRIVILEGES";
        };
      }
    ];
  };

  # make sure we don't crash because postgres isn't read
  systemd.services.bitwarden_rs.after = ["postgresql.service"];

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
