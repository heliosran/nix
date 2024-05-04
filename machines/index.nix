{ pkgs, ... }:
{
  imports = [
    ../shared/platform/cm3588-nas.nix
    ../shared/server.nix

    ../shared/applications/monitoring

    ../shared/applications/tailscale.nix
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
      ExecStart = "${pkgs.bcachefs-tools}/bin/bcachefs mount /dev/nvme0n1p1:/dev/nvme1n1p1:/dev/nvme2n1p1:/dev/nvme3n1p1 /media";
      ExecStop = "${pkgs.util-linux}/umount /media";
    };
  };
  environment.systemPackages = [ pkgs.bcachefs-tools ];

  hardware = {
    enableRedistributableFirmware = true;
    opengl.enable = true;
  };

  powerManagement.cpuFreqGovernor = "schedutil";
}
