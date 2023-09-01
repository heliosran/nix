{
  services.prometheus.scrapeConfigs = [
    {
      job_name = "gura";
      static_configs = [
        {
          targets = [
            "gura-n.0uptime.ts.0upti.me:9002" # node_exporter
            "gura-n.0uptime.ts.0upti.me:9010" # cadvisor
            "gura-n.0uptime.ts.0upti.me:9091" # promtail
          ];
        }
      ];
    }
  ];
}
