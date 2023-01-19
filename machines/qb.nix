{lib, ...}: {
  imports = [
    ../shared/platform/orangepi5.nix
    ../shared/server.nix
  ];

  boot.tmpOnTmpfs = lib.mkForce false;

  networking = {
    useDHCP = false;
    wireless.iwd.enable = true;
  };

  systemd.network = {
    wait-online.anyInterface = true;

    networks = {
      wired = {
        name = "eth0";
        DHCP = "yes";
        domains = ["home"];
      };

      wireless = {
        name = "wlx04421a5bae34";
        DHCP = "yes";
        domains = ["home"];
      };
    };
  };

  hardware.enableRedistributableFirmware = true;
}
