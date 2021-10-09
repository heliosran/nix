{ config, pkgs, ... }:
{
  imports = [
    ../common/environment.nix
    ../common/slim.nix

    ../base/rpi4.nix

    ../base/nginx.nix
    ../base/ssh.nix

    ../applications/grafana.nix
    ../applications/prometheus.nix
    ../applications/node_exporter.nix

    ../applications/blackbox_exporter.nix
    ../applications/scrape_router.nix
    ../applications/scrape_sayaka.nix
  ];

  users.groups.acme = { };

  networking = {
    hostName = "yui";

    # iwd will dhcp for us
    dhcpcd.enable = false;

    wireless.iwd = {
      enable = true;
      settings = {
        General.EnableNetworkConfiguration = true;
        Network.EnableIPv6 = true;
      };
    };
  };

  services.resolved.enable = true;
}
