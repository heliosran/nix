{
  services.prometheus.scrapeConfigs = [
    {
      job_name = "yui";
      static_configs = [
        {
          targets = [
            "yui.0uptime.ts.0upti.me:9002" # node_exporter
            "yui.0uptime.ts.0upti.me:9004" # nginx
            "yui.0uptime.ts.0upti.me:9010" # cadvisor
          ];
        }
      ];
    }
  ];
}
