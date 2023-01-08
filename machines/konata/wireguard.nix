{pkgs, ...}: let
  ipv4 = "10.10.0.1";
  ipv6 = "fdb0:6e09:474b::1";
in {
  networking = {
    nat = {
      enable = true;
      enableIPv6 = true;
      internalInterfaces = ["wg0"];
    };

    firewall = {
      allowedUDPPorts = [51820];
      interfaces.wg0 = {
        allowedTCPPorts = [53];
        allowedUDPPorts = [53];
      };
      extraCommands = "ip46tables -t nat -A PREROUTING -p udp --dport 51821 -j REDIRECT --to-port 51820";
    };
  };

  systemd.network = {
    netdevs.wg0 = {
      netdevConfig = {
        Name = "wg0";
        Kind = "wireguard";
      };
      wireguardConfig = {
        ListenPort = 51820;
        PrivateKeyFile = "/run/agenix/wireguard";
      };
    };
    networks.wg0 = {
      name = "wg0";
      address = ["${ipv4}/16" "${ipv6}/48"];
    };
  };

  age.secrets.wireguard = {
    file = ../../secrets/wireguard.age;
    owner = "systemd-network";
  };

  services = {
    dnsmasq = {
      enable = true;

      settings = {
        server = ["1.1.1.1" "1.0.0.1" "8.8.8.8" "8.8.4.4"];
        cache-size = 5000;
        hostsdir = "/run/chinatsu/hosts";
        host-record = "server.vpn.0upti.me,${ipv4},${ipv6}";

        dnssec = true;
        conf-file = [
          # add dnssec trust anchors
          "${pkgs.dnsmasq}/share/dnsmasq/trust-anchors.conf"
          # add back the default config path used by tailscale
          "/etc/dnsmasq-conf.conf"
        ];
      };
    };

    resolved.enable = false;

    nginx.virtualHosts."server.vpn.0upti.me" = {
      listen = [
        {
          addr = "${ipv4}";
          port = 80;
        }
        {
          addr = "[${ipv6}]";
          port = 80;
        }
        {
          addr = "${ipv4}";
          port = 443;
          ssl = true;
        }
        {
          addr = "[${ipv6}]";
          port = 443;
          ssl = true;
        }
      ];

      forceSSL = true;
      useACMEHost = "main";

      locations."/check" = {
        return = "200";
        extraConfig = "add_header Access-Control-Allow-Origin *;";
      };
    };
  };
}
