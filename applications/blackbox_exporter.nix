{
  services.prometheus = {
    exporters.blackbox = {
      enable = true;
      configFile = ./blackbox_exporter.yaml;
      port = 9003;
    };

    scrapeConfigs = [
      {
        job_name = "blackbox";
        metrics_path = "/probe";
        params.module = [ "http_2xx" ];
        static_configs = [{
          targets = [
            "https://google.com/"
            "https://api.telegram.org/"
          ];
        }];
        relabel_configs = [
          {
            source_labels = [ "__address__" ];
            target_label = "__param_target";
          }
          {
            source_labels = [ "__param_target" ];
            target_label = "instance";
          }
          {
            target_label = "__address__";
            replacement = "localhost:9003";
          }
        ];
      }
    ];
  };
}
