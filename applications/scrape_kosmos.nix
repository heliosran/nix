{
  services.prometheus.scrapeConfigs = [
    {
      job_name = "kosmos";
      static_configs = [{
        targets = [
          "10.10.0.55:9002"
          "10.10.0.55:9003"
        ];
      }];
    }
  ];
}
