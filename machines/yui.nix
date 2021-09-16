{ config, pkgs, ... }:
let
  secrets = import (../secrets.nix);
in
{
  imports = [
    ../common.nix
    ../base/rpi4.nix

    ../base/nginx.nix
    ../base/postgres.nix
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

    wireless = {
      enable = true;
      networks."${secrets.wireless.ssid}".psk = secrets.wireless.psk;
    };
  };
}
