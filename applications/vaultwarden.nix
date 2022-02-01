{ lib, ... }:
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

      databaseUrl = "postgresql://vaultwarden@/vaultwarden";

      domain = "https://bw.0upti.me";
      signupsAllowed = false;
    };

    environmentFile = "/run/agenix/vaultwarden";
  };

  age.secrets.vaultwarden.file = ../secrets/vaultwarden.age;

  services.postgresql = {
    ensureDatabases = [ "vaultwarden" ];
    ensureUsers = [
      {
        name = "vaultwarden";
        ensurePermissions = {
          "DATABASE vaultwarden" = "ALL PRIVILEGES";
        };
      }
    ];
  };

  # make sure we don't crash because postgres isn't ready
  systemd.services.vaultwarden.after = [ "postgresql.service" ];

  # FIXME: work around broken validation
  systemd.services.vaultwarden.aliases = lib.mkForce [ ];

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
