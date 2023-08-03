{
  services.prometheus.scrapeConfigs = [
    {
      job_name = "konata";
      static_configs = [
        {
          targets = [
            "gura.0uptime.ts.0upti.me:9002" # node_exporter
            "gura.0uptime.ts.0upti.me:9010" # cadvisor
            "gura.0uptime.ts.0upti.me:9091" # promtail
          ];
        }
      ];
    }
  ];
}
