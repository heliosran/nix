let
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

    wireguard.interfaces.wg0 = {
      ips = ["${ipv4}/16" "${ipv6}/48"];
      listenPort = 51820;
      privateKeyFile = "/run/agenix/wireguard";
    };
  };

  age.secrets.wireguard.file = ../../secrets/wireguard.age;

  services = {
    dnsmasq = {
      enable = true;

      servers = [
        # Cloudflare DNS
        "1.1.1.1"
        "1.0.0.1"
        "2606:4700:4700::1111"
        "2606:4700:4700::1001"

        # Google as fallback
        "8.8.8.8"
      ];

      extraConfig = ''
        cache-size=5000
        hostsdir=/run/chinatsu/hosts
        host-record=server.vpn.0upti.me,${ipv4},${ipv6}
      '';
    };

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
