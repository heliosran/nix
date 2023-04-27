{
  inputs,
  lib,
  ...
}: {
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

    ./qb/grafana/grafana.nix
    ./qb/grafana/prometheus.nix
    ./qb/grafana/loki.nix
    ./qb/grafana/tempo.nix

    ./qb/grafana/blackbox_exporter.nix

    ./qb/grafana/scrape_akane.nix
    ./qb/grafana/scrape_konata.nix
    ./qb/grafana/scrape_qb.nix
    ./qb/grafana/scrape_router.nix
    ./qb/grafana/scrape_sayaka.nix
    ./qb/grafana/scrape_yui.nix

    inputs.scd4x-exporter.nixosModules.default

    ./qb/succ-proxy.nix

    # ./qb/urlwatch.nix
  ];

  boot.tmp.useTmpfs = lib.mkForce false;

  fileSystems."/mnt/junk" = {
    device = "/dev/disk/by-label/junk";
    fsType = "btrfs";
    options = ["nofail" "compress=zstd"];
  };

  networking = {
    useDHCP = false;
    wireless.iwd = {
      enable = true;
      settings.General.Country = "RU";
    };
  };

  systemd.network = {
    enable = true;
    wait-online.anyInterface = true;

    networks = {
      wired = {
        name = "end1";
        DHCP = "yes";
        domains = ["home"];
      };

      wireless = {
        name = "wlan0";
        DHCP = "yes";
        domains = ["home"];
      };
    };
  };

  hardware.enableRedistributableFirmware = true;
  powerManagement.cpuFreqGovernor = "ondemand";

  services.scd4x-exporter = {
    enable = true;
    i2cDevice = "/dev/i2c-1";
    listenAddress = "0.0.0.0:9099";
  };
}
