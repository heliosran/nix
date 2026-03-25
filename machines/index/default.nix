{ config, pkgsHost, ... }:
let
  crossPkgs = pkgsHost.pkgsCross.aarch64-multiplatform;
in
{
  imports = [
    ../../shared/platform/cm3588-nas.nix
    ../../shared/server.nix
    ../../shared/homenet.nix

    ../../shared/applications/server/acme
    ../../shared/applications/server/nginx.nix
    ../../shared/applications/server/postgres.nix

    ../../shared/applications/monitoring

    ../../shared/applications/netbird-client.nix
    ../../shared/applications/tailscale.nix

    ./oauth2-proxy

    ./media/bazarr.nix
    ./media/bitmagnet.nix
    # ./media/flaresolverr.nix
    ./media/group.nix
    ./media/i2p.nix
    ./media/jellyfin.nix
    ./media/ksmbd.nix
    ./media/lidarr.nix
    ./media/prowlarr.nix
    ./media/qbittorrent
    ./media/radarr.nix
    ./media/sonarr.nix
    ./media/yggdrasil.nix

    ./opencloud.nix
    ./paperless

    # ../../utils/upgrade-postgres.nix
  ];

  fileSystems."/media" = {
    device = "/dev/disk/by-label/data";
    fsType = "bcachefs";
    options = [
      "version_upgrade=compatible"
      "discard"
      "errors=fix_safe"
      "x-systemd.wants=/dev/disk/by-id/nvme-WD_Green_SN350_2TB_234258800423"
      "x-systemd.wants=/dev/disk/by-id/nvme-WD_Green_SN350_2TB_234258802035"
      "x-systemd.wants=/dev/disk/by-id/nvme-WD_Green_SN350_2TB_234258804069"
      "x-systemd.wants=/dev/disk/by-id/nvme-WD_Green_SN350_2TB_234258804095"
    ];
  };

  networking = {
    useDHCP = false;
    firewall.allowedUDPPorts = [ 5353 ]; # mDNS
  };

  systemd.network = {
    enable = true;

    networks.wired = {
      name = "en*";
      DHCP = "yes";
      domains = [ "home" ];
      networkConfig.MulticastDNS = true;
    };
  };

  boot.kernelParams = [
    # Needed to fit in all the NVMe
    "cma=256M"
    # Redirect console to a UART that's not weirdly shorted
    "console=feb90000.serial:0.0,1500000n8"
  ];

  services.postgresql.dataDir = "/media/postgresql/${config.services.postgresql.package.psqlSchema}";

  hardware.enableRedistributableFirmware = true;

  system.build.uboot = crossPkgs.ubootCM3588NAS.overrideAttrs (old: {
    patches = old.patches or [ ] ++ [ ../../hacks/cm3588-uart6.patch ];
  });
}
