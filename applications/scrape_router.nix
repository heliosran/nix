{
  services.prometheus.scrapeConfigs = [
    {
      job_name = "router";
      static_configs = [{
        targets = [ "openwrt.local:9100" ];
      }];
    }
  ];
}
