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

  fileSystems."/media" = {
    device = "/dev/nvme0n1p1:/dev/nvme1n1p1:/dev/nvme2n1p1:/dev/nvme3n1p1";
    fsType = "bcachefs";
  };

  hardware = {
    enableRedistributableFirmware = true;
    opengl.enable = true;
  };

  powerManagement.cpuFreqGovernor = "schedutil";
}
