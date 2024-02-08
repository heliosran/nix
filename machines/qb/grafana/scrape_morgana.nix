{
  services.prometheus.scrapeConfigs = [
    {
      job_name = "morgana";
      static_configs = [
        {
          targets = [
            "morgana:9002" # node_exporter
            "morgana:9004" # nginx
            "morgana:9010" # cadvisor
          ];
        }
      ];
    }
  ];
}
