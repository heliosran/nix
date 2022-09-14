{
  services.prometheus.scrapeConfigs = [
    {
      # FIXME: figure this out somehow
      job_name = "konata";
      static_configs = [
        {
          targets = [
            "konata.vpn.0upti.me:9002" # node_exporter
            "konata.vpn.0upti.me:9003" # postgres
            "konata.vpn.0upti.me:9004" # nginx
            "konata.vpn.0upti.me:9005" # chinatsu
            "konata.vpn.0upti.me:9010" # cadvisor
            "konata.vpn.0upti.me:9091" # promtail
            "konata.vpn.0upti.me:9092" # headscale
          ];
        }
      ];
    }
  ];
}
