{
  systemd.network = {
    enable = true;

    netdevs.br-lan = {
      netdevConfig = {
        Name = "br-lan";
        Kind = "bridge";
      };
    };

    networks.lan-ports = {
      matchConfig.Name = "lan*";
      networkConfig.Bridge = "br-lan";
    };

    networks.downstream = {
      name = "br-lan";

      linkConfig.RequiredForOnline = false;

      networkConfig = {
        Address = "10.1.1.1/24";
        DHCPServer = true;
        IPMasquerade = "ipv4";
        ConfigureWithoutCarrier = true;
      };
    };
  };
}
