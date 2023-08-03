{
  services.prometheus.scrapeConfigs = [
    {
      job_name = "sayaka";
      static_configs = [
        {
          targets = [
            "sayaka-l.0uptime.ts.0upti.me:9002" # node_exporter
            "sayaka-l.0uptime.ts.0upti.me:9010" # cadvisor
            "sayaka-l.0uptime.ts.0upti.me:9091" # promtail
            "sayaka-w.0uptime.ts.0upti.me:9182" # ohmgraphite
            "sayaka-w.0uptime.ts.0upti.me:9183" # wmi_exporter
          ];
        }
      ];
    }
  ];
}
