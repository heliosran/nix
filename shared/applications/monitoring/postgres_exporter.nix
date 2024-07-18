{
  services = {
    prometheus.exporters.postgres = {
      enable = true;
      port = 9003;
      dataSourceName = "user=postgres-exporter database=postgres host=/run/postgresql sslmode=disable";
      extraFlags = [
        "--auto-discover-databases"
        "--collector.long_running_transactions"
        "--collector.stat_activity_autovacuum"
        "--collector.stat_statements"
      ];
    };

    postgresql = {
      settings.shared_preload_libraries = "pg_stat_statements";
      ensureUsers = [ { name = "postgres-exporter"; } ];
    };

    grafana-agent.settings.metrics.configs = [
      {
        name = "postgres";
        scrape_configs = [
          {
            job_name = "postgres";
            static_configs = [ { targets = [ "localhost:9003" ]; } ];
          }
        ];
      }
    ];
  };
}
