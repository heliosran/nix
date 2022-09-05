{
  inputs,
  pkgs,
  ...
}: {
  imports = [
    ../shared/platform/rpi4.nix
    # ../hacks/pi-gpu.nix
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

    # ./yui/grafana/scrape_konata.nix
    ./yui/grafana/scrape_kosmos.nix
    ./yui/grafana/scrape_router.nix
    ./yui/grafana/scrape_sayaka.nix
    ./yui/grafana/scrape_umaru.nix
    ./yui/grafana/scrape_yui.nix

    ./yui/n8n/n8n.nix
    ./yui/n8n/redis.nix

    inputs.scd4x-exporter.nixosModules.default
  ];

  users.groups.acme = {};

  networking = {
    interfaces.eth0.useDHCP = true;

    wireless.iwd = {
      enable = true;
      settings = {
        General.EnableNetworkConfiguration = true;
        Network.EnableIPv6 = true;
      };
    };

    wireguard.interfaces.wg0 = {
      ips = ["10.10.0.58/16" "fdb0:6e09:474b::3a/48"];
      privateKeyFile = "/run/agenix/wireguard-yui";

      peers = [
        {
          endpoint = "0upti.me:51821";
          allowedIPs = ["10.10.0.0/16" "fdb0:6e09:474b::/48"];
          publicKey = "4qLu8VJ2Lq/4mTSx9zY8IQwAs02dTvAB0zdySf2mimo=";
          persistentKeepalive = 30;
        }
      ];
    };
  };

  age.secrets.wireguard-yui.file = ../secrets/wireguard-yui.age;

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
