{config, ...}: {
  services.promtail = {
    enable = true;
    configuration = {
      server.disable = true;
      clients = [
        {
          url = "http://10.10.0.58:9090/api/prom/push"; # yui
        }
      ];
      scrape_configs = [
        {
          job_name = "system";
          journal = {
            max_age = "12h";
            labels = {
              job = "systemd-journal";
              host = config.networking.hostName;
            };
          };
          relabel_configs = [
            {
              source_labels = ["__journal__systemd_unit"];
              target_label = "unit";
            }
          ];
        }
      ];
    };
  };
}
