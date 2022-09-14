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

      settings = {
        ip_prefixes = ["100.64.0.0/10" "fd7a:115c:a1e0::/48"];
        metrics_listen_addr = "0.0.0.0:9092";
      };
    };

    tailscale.enable = true;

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

  networking.firewall.interfaces.tailscale0.allowedTCPPorts = [9092];

  environment.systemPackages = [pkgs.headscale];
}
