{ inputs, ... }:
{
  imports = [
    ../shared/platform/orangepi5.nix
    ../shared/server.nix

    ../shared/applications/server/acme.nix
    ../shared/applications/server/nginx.nix
    ../shared/applications/server/postgres.nix

    ../shared/applications/monitoring
    ../shared/applications/monitoring/nginx_exporter.nix
    ../shared/applications/monitoring/postgres_exporter.nix

    ../shared/applications/tailscale.nix

    ./qb/oauth2-proxy.nix

    ./qb/grafana/grafana.nix
    ./qb/grafana/loki.nix
    ./qb/grafana/mimir.nix
    ./qb/grafana/tempo.nix

    ./qb/grafana/blackbox_exporter.nix

    ./qb/grafana/scrape_akane.nix
    ./qb/grafana/scrape_router.nix
    ./qb/grafana/scrape_sayaka.nix

    inputs.scd4x-exporter.nixosModules.default

    ./qb/hass/hass.nix
    ./qb/hass/flashmq
    ./qb/succ-proxy.nix

    ./qb/urlwatch/config.nix
  ];

  networking = {
    useDHCP = false;
    wireless.iwd = {
      enable = true;
      settings.General.Country = "RU";
    };
    firewall.allowedUDPPorts = [ 5353 ]; # mDNS
  };

  systemd.network = {
    enable = true;
    wait-online.anyInterface = true;

    networks = {
      wired = {
        name = "en*";
        DHCP = "yes";
        domains = [ "home" ];
        networkConfig.MulticastDNS = true;
      };

      wireless = {
        name = "wl*";
        DHCP = "yes";
        domains = [ "home" ];
        networkConfig.MulticastDNS = true;
      };
    };
  };

  hardware = {
    enableRedistributableFirmware = true;

    deviceTree.overlays = [
      {
        name = "opi5-sata";
        # FIXME: very bad hack
        filter = "rk3588s-orangepi-5.dtb";
        dtsText = ''
          /dts-v1/;
          /plugin/;
          / {
            compatible = "xunlong,orangepi-5";
          };

          &pcie2x1l2 {
            status = "disabled";
          };

          &sata0 {
            status = "okay";

            sata-port@0 {
              target-supply = <&vcc3v3_pcie20>;
            };
          };
        '';
      }
      {
        name = "opi5-i2c";
        filter = "rk3588s-orangepi-5.dtb";
        dtsText = ''
          /dts-v1/;
          /plugin/;
          / {
            compatible = "xunlong,orangepi-5";
          };

          &i2c1 {
            pinctrl-0 = <&i2c1m2_xfer>;
            status = "okay";
          };
        '';
      }
    ];
  };

  powerManagement.cpuFreqGovernor = "schedutil";

  services = {
    scd4x-exporter = {
      enable = true;
      i2cDevice = "/dev/i2c-1";
      listenAddress = "0.0.0.0:9099";
    };

    grafana-agent.settings.metrics.configs = [
      {
        name = "scd4x";
        scrape_configs = [
          {
            job_name = "scd4x";
            static_configs = [ { targets = [ "localhost:9099" ]; } ];
          }
        ];
      }
    ];
  };
}
