{
  services.prometheus.scrapeConfigs = [
    {
      job_name = "sayaka";
      static_configs = [
        {
          targets = ["sayaka.home:9182" "sayaka.home:9183"];
        }
      ];
    }
  ];
}
