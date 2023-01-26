{lib, ...}: {
  imports = [
    ../shared/platform/orangepi5.nix
    ../shared/server.nix

    ../shared/tailscale.nix

    ../shared/server/node_exporter.nix
    ../shared/server/cadvisor.nix
    ../shared/server/promtail.nix
  ];

  boot.tmpOnTmpfs = lib.mkForce false;

  fileSystems."/mnt/junk" = {
    device = "/dev/disk/by-label/junk";
    fsType = "btrfs";
    options = ["nofail"];
  };

  networking = {
    useDHCP = false;
    wireless.iwd.enable = true;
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
}
