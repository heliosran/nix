{
  services.prometheus.scrapeConfigs = [
    {
      job_name = "yui";
      static_configs = [
        {
          targets = [
            "localhost:9002" # node_exporter
            "localhost:9004" # nginx
            "localhost:9010" # cadvisor
            "localhost:9090" # loki
            "localhost:9091" # promtail
            "localhost:9190" # tempo
            "localhost:9099" # scd4x
          ];
        }
      ];
    }
  ];
}
