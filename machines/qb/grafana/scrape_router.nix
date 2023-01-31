{
  services.prometheus.scrapeConfigs = [
    {
      job_name = "router";
      static_configs = [
        {
          targets = ["openwrt.home:9100"];
        }
      ];
    }
  ];
}
