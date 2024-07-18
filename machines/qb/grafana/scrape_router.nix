{
  services.grafana-agent.settings.metrics.configs = [
    {
      name = "router";
      scrape_configs = [
        {
          job_name = "router";
          static_configs = [ { targets = [ "openwrt.home:9100" ]; } ];
        }
      ];
    }
  ];
}
