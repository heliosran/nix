{
  services.prometheus.scrapeConfigs = [
    {
      job_name = "konata";
      static_configs = [
        {
          targets = [
            "server.vpn.0upti.me:9002"
            "server.vpn.0upti.me:9003"
            "server.vpn.0upti.me:9004"
            "server.vpn.0upti.me:9005"
            "kosmos.vpn.0upti.me:9010"
          ];
        }
      ];
    }
  ];
}
