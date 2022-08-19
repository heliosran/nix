{
  services.prometheus.scrapeConfigs = [
    {
      job_name = "kos-mos";
      static_configs = [
        {
          targets = [
            "kosmos.vpn.0upti.me:9002" # node_exporter
            "kosmos.vpn.0upti.me:9003" # minecraft
            "kosmos.vpn.0upti.me:9004" # nginx
            "kosmos.vpn.0upti.me:9010" # cadvisor
            "kosmos.vpn.0upti.me:9091" # promtail
          ];
        }
      ];
    }
  ];
}
