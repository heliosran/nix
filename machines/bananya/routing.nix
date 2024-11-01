{
  networking.nftables = {
    enable = true;
    checkRuleset = false; # doesn't support flowtables

    tables.nat = {
      name = "nat";
      family = "ip"; # v4
      content = ''
        flowtable f {
          hook ingress priority 0;
          devices = { "lan1", "lan2", "lan3", "lan-sfp", "wl24g", "wl5g", "wl6g", "wan", "wan-sfp" };
          counter;
          # FIXME: doesn't work yet
          # flags offload;
        }

        chain prerouting {
          type nat hook prerouting priority dstnat; policy accept;
        }

        chain forward {
          type filter hook forward priority 0; policy accept;
          meta l4proto { tcp, udp } flow add @f;
        }

        chain postrouting {
          type nat hook postrouting priority srcnat; policy accept;
          iifname "br-lan" masquerade;
        }
      '';
    };
  };
}
