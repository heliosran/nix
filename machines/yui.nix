{pkgs, ...}: {
  imports = [
    ../profiles/platform/rpi4.nix
    # ../hacks/pi-gpu.nix
    ../profiles/server.nix

    ../applications/base/nginx.nix

    ../applications/grafana.nix
    ../applications/prometheus.nix
    ../applications/loki.nix
    ../applications/tempo.nix

    ../applications/blackbox_exporter.nix

    ../applications/node_exporter.nix
    ../applications/cadvisor.nix
    ../applications/promtail.nix

    ../applications/scrape_konata.nix
    ../applications/scrape_kosmos.nix
    ../applications/scrape_router.nix
    ../applications/scrape_sayaka.nix
    ../applications/scrape_yui.nix

    ../applications/n8n.nix
    ../applications/redis.nix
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
}
