{
  services = {
    kea = {
      dhcp4 = {
        enable = true;
        settings = {
          valid-lifetime = 3600;
          renew-timer = 900;
          rebind-timer = 1800;

          lease-database = {
            type = "memfile";
            persist = true;
            name = "/var/lib/kea/dhcp4.leases";
          };

          control-socket = {
            socket-type = "unix";
            socket-name = "/run/kea/dhcp4.sock";
          };

          interfaces-config = {
            dhcp-socket-type = "raw";
            interfaces = [ "br-lan" ];
          };

          option-data = [
            {
              name = "routers";
              data = "10.1.0.1";
            }
            {
              name = "domain-name-servers";
              data = "10.1.0.1";
            }
            {
              name = "domain-name";
              data = "home";
            }
          ];

          # FIXME: split up the pool, static leases
          subnet4 = [
            {
              id = 1;
              subnet = "10.1.0.0/16";
              pools = [ { pool = "10.1.0.2 - 10.1.0.254"; } ];
              reservations = [
                {
                  hw-address = "B4:8C:9D:01:F4:07";
                  ip-address = "10.1.1.2";
                  hostname = "akane";
                }
              ];
            }
          ];
        };
      };

      # FIXME: ddns?

      ctrl-agent = {
        enable = true;
        settings = {
          http-host = "127.0.0.1";
          http-port = 4000;
          control-sockets.dhcp4 = {
            socket-type = "unix";
            socket-name = "/run/kea/dhcp4.sock";
          };
        };
      };
    };

    prometheus.exporters.kea = {
      enable = true;
      controlSocketPaths = [
        "http://127.0.0.1:4000"
      ];
    };

    grafana-agent.settings.metrics.configs = [
      {
        name = "kea";
        scrape_configs = [
          {
            job_name = "kea";
            static_configs = [ { targets = [ "localhost:9547" ]; } ];
          }
        ];
      }
    ];
  };

  networking.firewall.interfaces.br-lan.allowedUDPPorts = [ 67 ];
}
