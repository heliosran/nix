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
      };

      wireless = {
        name = "wlan0";
        DHCP = "yes";
      };

      wg = {
        name = "wg0";
        address = ["10.10.0.58/16" "fdb0:6e09:474b::3a/48"];
      };
    };

    netdevs.wg0 = {
      netdevConfig = {
        Name = "wg0";
        Kind = "wireguard";
      };

      wireguardConfig.PrivateKeyFile = "/run/agenix/wireguard-yui";
      wireguardPeers = [
        {
          wireguardPeerConfig = {
            Endpoint = "0upti.me:51821";
            AllowedIPs = ["10.10.0.0/16" "fdb0:6e09:474b::/48"];
            PublicKey = "4qLu8VJ2Lq/4mTSx9zY8IQwAs02dTvAB0zdySf2mimo=";
            PersistentKeepalive = 30;
          };
        }
      ];
    };
  };

  age.secrets.wireguard-yui = {
    file = ../secrets/wireguard-yui.age;
    owner = "systemd-network";
  };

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
