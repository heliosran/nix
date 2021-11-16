{ pkgs, ... }:
{
  services.vaultwarden = {
    enable = true;

    dbBackend = "postgresql";
    package = pkgs.vaultwarden.overrideAttrs (old: {
      preBuild = ''sed -i s/1.57/1.56/ Cargo.toml'';
    });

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

    environmentFile = "/run/secrets/vaultwarden";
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
