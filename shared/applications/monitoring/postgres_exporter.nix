{
  services = {
    prometheus.exporters.postgres = {
      enable = true;
      port = 9003;
      dataSourceName = "user=postgres-exporter database=postgres host=/run/postgresql sslmode=disable";
      extraFlags = [ "--auto-discover-databases" ];
    };

    postgresql.ensureUsers = [ { name = "postgres-exporter"; } ];
  };

  networking.firewall.interfaces.tailscale0.allowedTCPPorts = [ 9003 ];
}
