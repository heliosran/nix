{
  services.prometheus.scrapeConfigs = [
    {
      job_name = "sayaka";
      static_configs = [
        {
          targets = [
            "sayaka-l:9002" # node_exporter
            "sayaka-l:9010" # cadvisor
            "sayaka-l:9091" # promtail
            "sayaka-w:9182" # ohmgraphite
            "sayaka-w:9183" # wmi_exporter
          ];
        }
      ];
    }
  ];
}
