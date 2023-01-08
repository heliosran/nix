{
  inputs,
  pkgs,
  ...
}: {
  imports = [
    ../shared/platform/rpi4.nix
    ../shared/server.nix

    ../shared/server/nginx.nix

    ./yui/grafana/grafana.nix
    ./yui/grafana/prometheus.nix
    ./yui/grafana/loki.nix
    ./yui/grafana/tempo.nix

    ./yui/grafana/blackbox_exporter.nix
    ../shared/server/node_exporter.nix
    ../shared/server/nginx_exporter.nix
    ../shared/server/cadvisor.nix
    ../shared/server/promtail.nix

    ./yui/grafana/scrape_konata.nix
    # ./yui/grafana/scrape_kos-mos.nix
    ./yui/grafana/scrape_router.nix
    ./yui/grafana/scrape_sayaka.nix
    ./yui/grafana/scrape_yui.nix

    ./yui/n8n/n8n.nix
    ./yui/n8n/redis.nix

    inputs.scd4x-exporter.nixosModules.default

    ./yui/3dp
    ./yui/succ-proxy.nix
  ];

  users.groups.acme = {};

  networking = {
    useDHCP = false;
    wireless.iwd.enable = true;
  };

  systemd.network = {
    enable = true;
    wait-online.anyInterface = true;

    networks = {
      wired = {
        name = "eth0";
        DHCP = "yes";
        domains = ["home"];
      };

      wireless = {
        name = "wlan0";
        DHCP = "yes";
        domains = ["home"];
      };

      tailscale = {
        name = "tailscale0";
        linkConfig.Unmanaged = true;
      };
    };
  };

  services.tailscale.enable = true;

  environment.systemPackages = with pkgs; [iw iotop];

  # make console font readable on 27" 1440p
  console = {
    font = "ter-i32b";
    packages = [pkgs.terminus_font];
    earlySetup = true;
  };

  services.scd4x-exporter = {
    enable = true;
    i2cDevice = "/dev/i2c-3";
    listenAddress = "127.0.0.1:9099";
  };
}
