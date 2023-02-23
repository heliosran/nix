{
  services.prometheus.scrapeConfigs = [
    {
      job_name = "akane";
      static_configs = [
        {
          targets = [
            "akane.0uptime.ts.0upti.me:9002" # node_exporter
            "akane.0uptime.ts.0upti.me:9010" # cadvisor
            "akane.0uptime.ts.0upti.me:9182" # ohmgraphite
            "akane.0uptime.ts.0upti.me:9183" # wmi_exporter
          ];
        }
      ];
    }
  ];
}
