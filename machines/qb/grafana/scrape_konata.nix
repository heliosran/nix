{
  services.prometheus.scrapeConfigs = [
    {
      job_name = "konata";
      static_configs = [
        {
          targets = [
            "konata.0uptime.ts.0upti.me:9002" # node_exporter
            "konata.0uptime.ts.0upti.me:9003" # postgres
            "konata.0uptime.ts.0upti.me:9004" # nginx
            "konata.0uptime.ts.0upti.me:9005" # chinatsu
            "konata.0uptime.ts.0upti.me:9010" # cadvisor
            "konata.0uptime.ts.0upti.me:9091" # promtail
            "konata.0uptime.ts.0upti.me:9092" # headscale
          ];
        }
      ];
    }
    # {
    #   job_name = "synapse";
    #   metrics_path = "/_synapse/metrics";
    #   static_configs = [
    #     {
    #       targets = ["konata.0uptime.ts.0upti.me:9008"];
    #     }
    #   ];
    # }
  ];
}
