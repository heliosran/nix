{
  systemd.network = {
    netdevs.br-lan.netdevConfig = {
      Name = "br-lan";
      Kind = "bridge";
    };

    networks = {
      lan-ports = {
        matchConfig.Name = "lan*";
        networkConfig.Bridge = "br-lan";
      };

      downstream = {
        name = "br-lan";

        linkConfig.RequiredForOnline = false;

        networkConfig = {
          Address = "192.168.0.1/16";
          ConfigureWithoutCarrier = true;
          IPv6SendRA = true;
          DHCPPrefixDelegation = true;
        };

        ipv6SendRAConfig.Managed = true;

        dhcpPrefixDelegationConfig = {
          Announce = true;
          Assign = true;
        };
      };
    };
  };
}
