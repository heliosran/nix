{
  services.prometheus.scrapeConfigs = [
    {
      job_name = "yui";
      static_configs = [
        {
          targets = [
            "yui:9002" # node_exporter
            "yui:9004" # nginx
            "yui:9010" # cadvisor
            "yui:9099" # scd4x
          ];
        }
      ];
    }
  ];
}
