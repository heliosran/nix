{
  services.prometheus.scrapeConfigs = [
    {
      job_name = "sayaka";
      static_configs = [{
        targets = [ "sayaka.local:9182" "sayaka.local:9183" ];
      }];
    }
  ];
}
