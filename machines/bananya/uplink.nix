{ config, pkgs, ... }:
{
  boot = {
    extraModulePackages = [ config.boot.kernelPackages.amneziawg ];
    kernelModules = [ "amneziawg" ];
  };

  environment.systemPackages = [ pkgs.amneziawg-tools ];

  age.secrets.wg-private.file = ../../secrets/wg-bananya.age;

  systemd = {
    services = {
      any-uplink = {
        serviceConfig.Type = "oneshot";

        script = ''
          ${pkgs.systemd}/lib/systemd/systemd-networkd-wait-online \
            --interface=wan \
            --interface=wan-sfp \
            --operational-state=routable \
            --any
        '';
      };

      amneziawg = {
        after = [ "nftables.service" ];
        wantedBy = [ "network.target" ];

        serviceConfig = {
          Type = "oneshot";
          RemainAfterExit = true;
        };

        path = [
          pkgs.amneziawg-tools
          pkgs.iproute2
          pkgs.nftables
        ];

        script = ''
          ip link add awg type amneziawg

          awg set awg \
            private-key /run/agenix/wg-private \
            fwmark 0x01 \
            jc 5 \
            jmin 40 \
            jmax 70 \
            s1 10 \
            s2 5 \
            h1 1548060210 \
            h2 1423311709 \
            h3 1803398043 \
            h4 1351438416

          awg set awg \
            peer "4qLu8VJ2Lq/4mTSx9zY8IQwAs02dTvAB0zdySf2mimo=" \
            preshared-key /run/agenix/wg-private \
            endpoint 152.53.250.14:51822 \
            persistent-keepalive 30 \
            allowed-ips 0.0.0.0/0,::/0

          nft add flowtable inet software-offload f { devices = {"awg"} \; }
        '';

        preStop = ''
          ip link del awg
        '';
      };
    };

    network = {
      networks =
        let
          mkPonCfg =
            { name, mgmtAddress }:
            {
              inherit name;

              DHCP = "yes";

              linkConfig.RequiredForOnline = false;

              dhcpV6Config.WithoutRA = "solicit";

              addresses = [
                {
                  Address = mgmtAddress;
                  Scope = "link";
                }
              ];

              cakeConfig = {
                Bandwidth = "1G";
                NAT = true;
                PriorityQueueingPreset = "diffserv4";
                # ref: https://www.cisco.com/c/en/us/support/docs/switches/catalyst-pon-series/216230-understand-gpon-technology.html
                OverheadBytes =
                  5 # GEM frame header
                  + 6 # dst MAC
                  + 6 # src MAC
                  + 2 # ethertype
                  + 4 # FCS
                ;
                FlowIsolationMode = "triple";
              };
            };
        in
        {
          upstream-eth = mkPonCfg {
            name = "wan";
            mgmtAddress = "172.16.1.254/24";
          };

          upstream-sfp = mkPonCfg {
            name = "wan-sfp";
            mgmtAddress = "172.16.0.254/24";
          };

          amnezia = {
            name = "awg";
            address = [
              "10.11.0.78/32"
              "fdb0:6e09:474c::4e/128"
              "fdb0:6e09:474c:4e::/64"
            ];
            routes = [
              # route VPN subnet to VPN always
              {
                Destination = "10.11.0.0/16";
                Scope = "link";
              }
              {
                Destination = "fdb0:6e09:474c::1/48";
              }
              # table for splitbrain
              {
                Destination = "0.0.0.0/0";
                Table = "vpn";
                Scope = "link";
              }
              {
                Destination = "::/0";
                Table = "vpn";
              }
              # fallback for normal table
              {
                Destination = "0.0.0.0/0";
                Metric = 9999;
                Scope = "link";
              }
              {
                Destination = "::/0";
                Metric = 9999;
              }
            ];
            routingPolicyRules = [
              {
                Priority = 1;
                FirewallMark = "0x02/0xff";
                Table = "vpn";
                Family = "both";
              }
            ];

            linkConfig.RequiredForOnline = false;
          };
        };

      wait-online.ignoredInterfaces = [ "awg" ];

      config.networkConfig.RouteTable = "vpn:100";
    };
  };
}
