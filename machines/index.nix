{ pkgs, ... }:
{
  imports = [
    ../shared/platform/cm3588-nas.nix
    ../shared/server.nix

    ../shared/applications/server/acme.nix
    ../shared/applications/server/nginx.nix

    ../shared/applications/monitoring
    ../shared/applications/monitoring/nginx_exporter.nix

    ../shared/applications/tailscale.nix

    ./index/oauth2-proxy.nix

    ./index/media/bazarr.nix
    # FIXME: horked
    # ./index/media/flaresolverr.nix
    ./index/media/group.nix
    ./index/media/i2p.nix
    ./index/media/jellyfin.nix
    ./index/media/ksmbd.nix
    ./index/media/lidarr.nix
    ./index/media/prowlarr.nix
    ./index/media/radarr.nix
    ./index/media/shadowsocks.nix
    ./index/media/sonarr.nix
    ./index/media/transmission.nix
    ./index/media/yggdrasil.nix

    ./index/paperless.nix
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

  # Needed to fit in all the NVMe
  boot.kernelParams = [ "cma=256M" ];

  # FIXME: ugly workaround for systemd not understanding multi-device filesystems
  systemd.services.mount-media = rec {
    description = "Mount /media";

    bindsTo = [
      "dev-nvme0n1.device"
      "dev-nvme1n1.device"
      "dev-nvme2n1.device"
      "dev-nvme3n1.device"
    ];
    after = bindsTo ++ [ "local-fs-pre.target" ];

    wantedBy = [ "local-fs.target" ];
    before = [
      "umount.target"
      "local-fs.target"
    ];

    conflicts = [ "umount.target" ];

    unitConfig.DefaultDependencies = false;

    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
      ExecStart = "${pkgs.bcachefs-tools}/bin/bcachefs mount /dev/nvme0n1p1:/dev/nvme1n1p1:/dev/nvme2n1p1:/dev/nvme3n1p1 /media -o compression=zstd,version_upgrade=compatible,discard,errors=fix_safe";
      ExecStop = "${pkgs.util-linux}/bin/umount /media";
    };

    restartIfChanged = false;
  };
  environment.systemPackages = [ pkgs.bcachefs-tools ];

  hardware = {
    enableRedistributableFirmware = true;
    graphics.enable = true;
  };

  powerManagement.cpuFreqGovernor = "schedutil";
}
