{
  services.prometheus.scrapeConfigs = [
    {
      job_name = "kosmos";
      static_configs = [
        {
          targets = [
            "kosmos.vpn.0upti.me:9002"
            "kosmos.vpn.0upti.me:9003"
            "kosmos.vpn.0upti.me:9004"
            "kosmos.vpn.0upti.me:9010"
          ];
        }
      ];
    }
  ];
}
