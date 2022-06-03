{
  services.prometheus.scrapeConfigs = [
    {
      job_name = "yui";
      static_configs = [
        {
          targets = [
            "localhost:9002"
            "localhost:9004"
            "localhost:9010"
          ];
        }
      ];
    }
  ];
}
