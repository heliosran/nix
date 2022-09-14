{config, ...}: {
  services.promtail = {
    enable = true;
    configuration = {
      server = {
        http_listen_port = 9091;
        grpc_listen_port = 9096;
      };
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

  networking.firewall.interfaces.tailscale0.allowedTCPPorts = [9091];
}
