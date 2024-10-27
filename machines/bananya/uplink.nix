{
  networking.useDHCP = false;

  systemd.network = {
    enable = true;

    networks.upstream = {
      name = "wan";
      DHCP = "ipv4";
    };
  };
}
