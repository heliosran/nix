{
  services.prometheus.scrapeConfigs = [
    {
      job_name = "sayaka";
      static_configs = [
        {
          targets = [
            "sayaka.home:9182" # ohmgraphite
            "sayaka.home:9183" # wmi_exporter
          ];
        }
      ];
    }
  ];
}
