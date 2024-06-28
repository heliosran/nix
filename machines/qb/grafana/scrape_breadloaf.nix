{
  services.prometheus.scrapeConfigs = [
    {
      job_name = "breadloaf";
      static_configs = [
        {
          targets = [
            "breadloaf:9002" # node_exporter
            "breadloaf:9010" # cadvisor
          ];
        }
      ];
    }
  ];
}
