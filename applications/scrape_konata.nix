{
  services.prometheus.scrapeConfigs = [
    {
      job_name = "konata";
      static_configs = [{
        targets = [
          "10.10.0.1:9002"
          "10.10.0.1:9003"
          "10.10.0.1:9004"
          "10.10.0.1:9005"
        ];
      }];
    }
  ];
}
