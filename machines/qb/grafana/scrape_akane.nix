{
  services.prometheus.scrapeConfigs = [
    {
      job_name = "akane";
      static_configs = [
        {
          targets = [
            "akane-l.0uptime.ts.0upti.me:9002" # node_exporter
            "akane-l.0uptime.ts.0upti.me:9010" # cadvisor
            "akane-w.0uptime.ts.0upti.me:9182" # ohmgraphite
            "akane-w.0uptime.ts.0upti.me:9183" # wmi_exporter
          ];
        }
      ];
    }
  ];
}
