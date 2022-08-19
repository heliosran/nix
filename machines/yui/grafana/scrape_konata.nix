{
  services.prometheus.scrapeConfigs = [
    {
      job_name = "konata";
      static_configs = [
        {
          targets = [
            "server.vpn.0upti.me:9002" # node_exporter
            "server.vpn.0upti.me:9003" # postgres
            "server.vpn.0upti.me:9004" # nginx
            "server.vpn.0upti.me:9005" # chinatsu
            "server.vpn.0upti.me:9010" # cadvisor
            "server.vpn.0upti.me:9091" # promtail
          ];
        }
      ];
    }
  ];
}
