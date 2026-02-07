{ pkgs, utils, ... }:
{
  networking = {
    firewall = {
      filterForward = true;
      extraForwardRules = ''
        iifname "br-lan" accept;
      '';
    };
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
              type filter hook forward priority filter; policy accept;
              tcp flags syn tcp option maxseg size set rt mtu;
            }
          '';
        };

        software-offload = {
          name = "software-offload";
          family = "inet";
          content = ''
            flowtable f {
              hook ingress priority 0;
              devices = { "wan", "wan-sfp" };
              counter;
            }

            chain forward {
              type filter hook forward priority 0; policy accept;
              oifname { "wan", "wan-sfp" } meta l4proto { tcp, udp } flow offload @f counter;
              counter;
            }
          '';
        };

        hardware-offload = {
          name = "hardware-offload";
          family = "inet";
          content = ''
            flowtable f {
              hook ingress priority 0;
              devices = { "lan-sfp", "wan", "wan-sfp" };
              counter;
              flags offload;
            }

            chain forward {
              type filter hook forward priority 0; policy accept;
              oifname { "wan", "wan-sfp" } flow offload @f counter;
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

  systemd.services.offload-bridge = rec {
    after = [
      "nftables.service"
      (utils.escapeSystemdPath "/sys/devices/virtual/net/br-lan.device")
    ]
    ++
      builtins.map
        (
          iface:
          utils.escapeSystemdPath "/sys/devices/platform/soc/11300000.pcie/pci0000:00/0000:00:00.0/0000:01:00.0/net/${iface}.device"
        )
        [
          "wl24g"
          "wl5g"
          "wl6g"
        ];
    wants = after;

    wantedBy = [ "network.target" ];

    serviceConfig.Type = "oneshot";

    path = [ pkgs.nftables ];

    script = ''
      nft add flowtable inet software-offload f { devices = {"br-lan"} \; }
      nft add flowtable inet hardware-offload f { devices = {"wl24g", "wl5g", "wl6g"} \; flags offload \; }
    '';
  };
}
