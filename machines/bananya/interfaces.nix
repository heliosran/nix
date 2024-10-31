{ lib, ... }:
{
  systemd.network.links =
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
      wl24g = "00:0c:43:26:60:10";
      wl5g = "00:0c:43:26:60:b8";
      wl6g = "00:0c:43:26:60:12";
    };
}
