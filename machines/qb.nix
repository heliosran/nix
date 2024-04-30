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
    ./qb/grafana/prometheus.nix
    ./qb/grafana/loki.nix
    ./qb/grafana/tempo.nix

    ./qb/grafana/blackbox_exporter.nix

    ./qb/grafana/scrape_akane.nix
    ./qb/grafana/scrape_gura.nix
    ./qb/grafana/scrape_konata.nix
    ./qb/grafana/scrape_index.nix
    ./qb/grafana/scrape_morgana.nix
    ./qb/grafana/scrape_qb.nix
    ./qb/grafana/scrape_router.nix
    ./qb/grafana/scrape_sayaka.nix
    # ./qb/grafana/scrape_yui.nix

    inputs.scd4x-exporter.nixosModules.default

    ./qb/hass/hass.nix
    ./qb/hass/flashmq

    ./qb/media/bazarr.nix
    ./qb/media/group.nix
    ./qb/media/i2p.nix
    ./qb/media/jellyfin.nix
    ./qb/media/ksmbd.nix
    ./qb/media/lidarr.nix
    ./qb/media/prowlarr.nix
    ./qb/media/qbittorrent.nix
    ./qb/media/radarr.nix
    ./qb/media/shadowsocks.nix
    ./qb/media/sonarr.nix
    ./qb/media/yggdrasil.nix

    ./qb/paperless.nix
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
    opengl.enable = true;
  };

  powerManagement.cpuFreqGovernor = "schedutil";

  services.scd4x-exporter = {
    enable = true;
    i2cDevice = "/dev/i2c-1";
    listenAddress = "0.0.0.0:9099";
  };
}
