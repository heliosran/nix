{
  services.prometheus.scrapeConfigs = [
    {
      job_name = "sayaka";
      static_configs = [
        {
          targets = [
            "sayaka.0uptime.ts.0upti.me:9002" # node_exporter
            "sayaka.0uptime.ts.0upti.me:9010" # cadvisor
            "sayaka.0uptime.ts.0upti.me:9182" # ohmgraphite
            "sayaka.0uptime.ts.0upti.me:9183" # wmi_exporter
          ];
        }
      ];
    }
  ];
}
