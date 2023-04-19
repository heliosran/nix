{
  services.prometheus.scrapeConfigs = [
    {
      job_name = "qb";
      static_configs = [
        {
          targets = [
            "qb.0uptime.ts.0upti.me:9002" # node_exporter
            "qb.0uptime.ts.0upti.me:9003" # postgres
            "qb.0uptime.ts.0upti.me:9004" # nginx
            "qb.0uptime.ts.0upti.me:9010" # cadvisor
            "qb.0uptime.ts.0upti.me:9091" # promtail
            "qb.0uptime.ts.0upti.me:9090" # loki
            "qb.0uptime.ts.0upti.me:9190" # tempo
            "qb.0uptime.ts.0upti.me:9099" # scd4x
          ];
        }
      ];
    }
  ];
}
