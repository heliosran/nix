{
  services.loki = {
    enable = true;

    configuration = {
      server = {
        http_listen_port = 9090;
        grpc_listen_port = 9095;
      };

      auth_enabled = false;

      common = {
        path_prefix = "/var/lib/loki";
        storage.filesystem = {
          chunks_directory = "/var/lib/loki/chunks";
          rules_directory = "/var/lib/loki/rules";
        };
        replication_factor = 1;
        ring = {
          instance_addr = "127.0.0.1";
          kvstore.store = "inmemory";
        };
      };

      schema_config = {
        configs = [
          {
            from = "2022-05-15";
            store = "boltdb-shipper";
            object_store = "filesystem";
            schema = "v11";
            index = {
              prefix = "index_";
              period = "24h";
            };
          }
        ];
      };

      ruler.alertmanager_url = "http://localhost:9001";
    };
  };

  networking.firewall.interfaces.tailscale0.allowedTCPPorts = [9090 9095];
}
