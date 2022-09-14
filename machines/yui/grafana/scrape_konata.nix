{
  services.prometheus.scrapeConfigs = [
    {
      # FIXME: figure this out somehow
      job_name = "konata";
      static_configs = [
        {
          targets = [
            "konata:9002" # node_exporter
            "konata:9003" # postgres
            "konata:9004" # nginx
            "konata:9005" # chinatsu
            "konata:9010" # cadvisor
            "konata:9091" # promtail
            "konata:9092" # headscale
          ];
        }
      ];
    }
  ];
}
