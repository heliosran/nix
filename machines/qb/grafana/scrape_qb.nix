{
  services.prometheus.scrapeConfigs = [
    {
      job_name = "qb";
      static_configs = [
        {
          targets = [
            "qb:9002" # node_exporter
            "qb:9003" # postgres
            "qb:9004" # nginx
            "qb:9010" # cadvisor
            "qb:9091" # promtail
            "qb:9090" # loki
            "qb:9190" # tempo
            "qb:9099" # scd4x
          ];
        }
      ];
    }
  ];
}
