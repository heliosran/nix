{ lib, pkgs, ... }:
{
  systemd = {
    network.links =
      let
        remap = iface: mac: {
          name = "50-${iface}";
          value = {
            matchConfig.MACAddress = mac;
            linkConfig.Name = iface;
          };
        };
        remapAll = lib.attrsets.mapAttrs' remap;
      in
      remapAll {
        wan-sfp = "02:57:ad:50:06:8b";
        lan-sfp = "02:57:ad:50:06:8a";
      };

    # This SFP module is extremely cursed.
    # The link needs to be up _first_, and only then can you
    # change the mode, and networkd does it the other way around.
    services.bonk-gpon = {
      wantedBy = [ "network.target" ];
      before = [ "network.target" ];

      serviceConfig.Type = "oneshot";

      path = [
        pkgs.ethtool
        pkgs.iproute2
      ];
      script = ''
        ip link set wan-sfp up
        ethtool -s wan-sfp autoneg off speed 1000 duplex full
      '';
    };
  };
}
