{
  services.prometheus.scrapeConfigs = [
    {
      job_name = "kos-mos";
      static_configs = [
        {
          targets = [
            "kos-mos:9002" # node_exporter
            "kos-mos:9003" # minecraft
            "kos-mos:9004" # nginx
            "kos-mos:9010" # cadvisor
            "kos-mos:9091" # promtail
          ];
        }
      ];
    }
  ];
}
