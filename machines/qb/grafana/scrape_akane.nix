{
  services.prometheus.scrapeConfigs = [
    {
      job_name = "akane";
      static_configs = [
        {
          targets = [
            "akane-l:9002" # node_exporter
            "akane-l:9010" # cadvisor
            "akane-w:9182" # ohmgraphite
            "akane-w:9183" # wmi_exporter
          ];
        }
      ];
    }
  ];
}
