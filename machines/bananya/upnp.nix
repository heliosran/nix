{ utils, ... }:
{
  services.miniupnpd = {
    enable = true;
    externalInterface = "wan-sfp";
    internalIPs = [ "br-lan" ];
    appendConfig = ''
      ext_allow_private_ipv4 = yes
      http_port = 40409
    '';
  };

  systemd.services.miniupnpd.after = [
    (utils.escapeSystemdPath "/sys/devices/virtual/net/br-lan.device")
  ];

  networking = {
    nftables.tables.miniupnpd.content = ''
      chain forward {
        type filter hook forward priority filter; policy drop;

        ct state vmap {
          invalid : drop,
          established : accept,
          related : accept,
          new : jump forward-allow,
          untracked : jump forward-allow,
        }
      }

      chain forward-allow {
        icmpv6 type != { router-renumbering, 139 } accept;
        iifname "br-lan" accept;
        jump miniupnpd;
      }
    '';

    firewall.interfaces.br-lan = {
      allowedTCPPorts = [ 40409 ];
      allowedUDPPorts = [ 1900 ];
    };
  };
}
