{pkgs, ...}: {
  services = {
    headscale = {
      enable = true;
      serverUrl = "https://ts.0upti.me/";
      port = 8085;

      database = {
        type = "postgres";
        host = "/run/postgresql";
        name = "headscale";
        user = "headscale";
      };

      dns.baseDomain = "ts.0upti.me";

      settings.metrics_listen_addr = "0.0.0.0:9092";
    };

    postgresql = {
      ensureDatabases = ["headscale"];
      ensureUsers = [
        {
          name = "headscale";
          ensurePermissions."DATABASE chinatsu" = "ALL PRIVILEGES";
        }
      ];
    };

    nginx.virtualHosts = {
      "ts.0upti.me" = {
        forceSSL = true;
        useACMEHost = "main";

        locations."/".proxyPass = "http://localhost:8085";
      };
    };
  };

  environment.systemPackages = [pkgs.headscale];
}
