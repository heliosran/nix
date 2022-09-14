{
  services.prometheus.scrapeConfigs = [
    {
      job_name = "umaru";
      static_configs = [
        {
          targets = [
            "umaru:9002" # node_exporter
            "umaru:9003" # postgres
            "umaru:9004" # nginx
            "umaru:9005" # chinatsu
            "umaru:9010" # cadvisor
            "umaru:9091" # promtail
          ];
        }
      ];
    }
  ];
}
