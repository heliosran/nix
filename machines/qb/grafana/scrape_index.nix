{
  services.prometheus.scrapeConfigs = [
    {
      job_name = "index";
      static_configs = [
        {
          targets = [
            "index:9002" # node_exporter
            "index:9004" # nginx
            "index:9010" # cadvisor
            "index:9091" # promtail
          ];
        }
      ];
    }
  ];
}
