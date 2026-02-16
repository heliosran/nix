{
  networking = {
    nftables = {
      enable = true;
      checkRuleset = false; # doesn't support flowtables

      tables = {
        nat = {
          name = "nat";
          family = "inet";
          content = ''
            chain nat {
              type nat hook postrouting priority srcnat; policy accept;
              iifname "br-lan" meta nfproto ipv4 counter masquerade;
              iifname "br-lan" oifname "awg" meta nfproto ipv6 counter masquerade;
            }
          '';
        };

        mss-clamp = {
          name = "mss-clamp";
          family = "inet";
          content = ''
            chain mss-clamp {
              type filter hook forward priority filter + 1; policy accept;
              tcp flags syn tcp option maxseg size set rt mtu;
            }
          '';
        };

        hardware-offload = {
          enable = false;
          name = "hardware-offload";
          family = "inet";
          content = ''
            flowtable f {
              hook ingress priority 0;
              devices = { "wan", "wan-sfp", "lan-sfp", "wl24g", "wl5g", "wl6g" };
              counter;
              flags offload;
            }

            chain forward {
              type filter hook forward priority filter + 2; policy accept;
              ip protocol { tcp, udp } flow add @f counter;
              ip6 nexthdr { tcp, udp } flow add @f counter;
              counter;
            }
          '';
        };

        software-offload = {
          enable = false;
          name = "software-offload";
          family = "inet";
          content = ''
            flowtable f {
              hook ingress priority 0;
              devices = { "wan", "wan-sfp", "awg", "lan-sfp", "wl24g", "wl5g", "wl6g" };
              counter;
            }

            chain forward {
              type filter hook forward priority filter + 3; policy accept;
              ip protocol { tcp, udp } flow add @f counter;
              ip6 nexthdr { tcp, udp } flow add @f counter;
              counter;
            }
          '';
        };

        zapret = {
          name = "zapret";
          family = "inet";

          content = ''
            chain zapret {
              type filter hook postrouting priority srcnat + 1; policy accept;
              oifname { "wan", "wan-sfp" } meta mark & 0x400000ff == 0x1 tcp dport {80, 443} counter ct original packets 1-6 queue num 200 bypass;
              oifname { "wan", "wan-sfp" } meta mark & 0x400000ff == 0x1 udp dport 443 counter ct original packets 1-6 queue num 200 bypass;
            }
          '';
        };
      };
    };
  };

  boot = {
    # has to be loaded before systemd-sysctl runs
    kernelModules = [ "nf_conntrack" ];
    kernel.sysctl = {
      "net.netfilter.nf_conntrack_buckets" = "262144";
      "net.netfilter.nf_conntrack_max" = "1048576";
      "net.ipv4.ip_forward_use_pmtu" = "1";
    };
  };

  services.zapret = {
    enable = true;
    configureFirewall = false;
    params = [
      "--dpi-desync-any-protocol=1"
      "--new"
      "--filter-l3=ipv4"
      "--dpi-desync=fake,multisplit"
      "--dpi-desync-ttl=3"
      "--dpi-desync-split-pos=1,midsld"
      "--new"
      "--filter-l3=ipv6"
      "--dpi-desync=fake,multisplit"
      "--dpi-desync-ttl=1"
      "--dpi-desync-split-pos=1"
    ];
  };
}
