{
  config,
  pkgs,
  ...
}:
# FIXME: upstream maybe?
let
  ipv4 = "10.10.0.1";
  ipv6 = "fdb0:6e09:474b::1";

  aipv4 = "10.11.0.1";
  aipv6 = "fdb0:6e09:474c::1";
in
{
  boot = {
    extraModulePackages = [
      (config.boot.kernelPackages.amneziawg.overrideAttrs (old: {
        patches = old.patches or [ ] ++ [ ../../../../hacks/awg-619.patch ];
      }))
    ];
    kernelModules = [ "amneziawg" ];
  };

  networking = {
    nat = {
      enable = true;
      enableIPv6 = true;
      internalIPs = [
        "${ipv4}/16"
        "${aipv4}/16"
      ];
      internalIPv6s = [
        "${ipv6}/48"
        "${aipv6}/48"
      ];
    };

    firewall = {
      allowedUDPPorts = [
        51820
        51822
      ];
      interfaces.wg0 = {
        allowedTCPPorts = [ 53 ];
        allowedUDPPorts = [ 53 ];
      };
      interfaces.awg0 = {
        allowedTCPPorts = [ 53 ];
        allowedUDPPorts = [ 53 ];
      };
    };
  };

  systemd = {
    services = {
      amneziawg = {
        wantedBy = [ "network.target" ];

        path = [
          pkgs.iproute2
          pkgs.amneziawg-tools
        ];

        script = ''
          ip link add awg0 type amneziawg
          awg set awg0 \
            listen-port 51822 \
            private-key /run/agenix/wireguard/private-key \
            jc 5 \
            jmin 40 \
            jmax 70 \
            s1 10 \
            s2 5 \
            h1 1548060210 \
            h2 1423311709 \
            h3 1803398043 \
            h4 1351438416 
        '';
      };
    };

    network = {
      netdevs.wg0 = {
        netdevConfig = {
          Name = "wg0";
          Kind = "wireguard";
        };
        wireguardConfig = {
          ListenPort = 51820;
          PrivateKeyFile = "/run/agenix/wireguard/private-key";
        };
      };
      networks = {
        wg0 = {
          name = "wg0";
          address = [
            "${ipv4}/16"
            "${ipv6}/48"
          ];
        };
        awg0 = {
          name = "awg0";
          address = [
            "${aipv4}/16"
            "${aipv6}/48"
          ];
        };
      };

      wait-online.ignoredInterfaces = [
        "wg0"
        "awg0"
      ];
    };
  };

  age.secrets."wireguard/private-key" = {
    file = ./secrets/private-key.age;
    owner = "systemd-network";
  };

  services = {
    dnsmasq = {
      enable = true;
      resolveLocalQueries = false;

      settings = {
        # proxy to local resolved
        server = [
          "1.1.1.1"
          "1.0.0.1"
        ];
        interface = [
          "wg0"
          "awg0"
        ];
        bind-interfaces = true;
        cache-size = 5000;
        host-record = "server.vpn.0upti.me,${ipv4},${ipv6}";
      };
    };

    nginx = {
      appendHttpConfig = ''
        map $server_addr $is_vpn_client {
          "${ipv4}" 1;
          "${ipv6}" 1;
          "${aipv4}" 1;
          "${aipv6}" 1;
          default 0;
        }
      '';

      virtualHosts."server.vpn.0upti.me" = {
        locations."/check" = {
          extraConfig = ''
            add_header Access-Control-Allow-Origin *;
            if ($is_vpn_client = 1) {
              return 200;
            }
            return 403;
          '';
        };
      };
    };
  };

  environment = {
    systemPackages = [
      pkgs.wireguard-tools
      pkgs.amneziawg-tools
    ];
  };
}
