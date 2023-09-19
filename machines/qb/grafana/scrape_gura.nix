{
  services.prometheus.scrapeConfigs = [
    {
      job_name = "gura";
      static_configs = [
        {
          targets = [
            "gura:9002" # node_exporter
            "gura:9010" # cadvisor
            "gura:9091" # promtail
          ];
        }
      ];
    }
  ];
}
