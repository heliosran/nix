{pkgs, ...}: let
  ipv4 = "10.10.0.1";
  ipv6 = "fdb0:6e09:474b::1";
  ndproxy = pkgs.callPackage ../../hacks/ndproxy {};
in {
  networking = {
    nat = {
      enable = true;
      enableIPv6 = true;
      internalIPs = ["${ipv4}/16"];
      internalIPv6s = ["${ipv6}/48"];
      forwardPorts = [
        {
          destination = "127.0.0.1:51820";
          proto = "udp";
          sourcePort = 51821;
        }
      ];
    };

    firewall = {
      allowedUDPPorts = [51820];
      interfaces.wg0 = {
        allowedTCPPorts = [53];
        allowedUDPPorts = [53];
      };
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
      address = ["${ipv4}/16" "${ipv6}/48" "2a01:4f9:c010:45c2::1/64"];
    };
  };

  age.secrets.wireguard = {
    file = ../../secrets/wireguard.age;
    owner = "systemd-network";
  };

  services = {
    dnsmasq = {
      enable = true;
      resolveLocalQueries = false;

      settings = {
        # proxy to local resolved
        server = ["127.0.0.53"];
        interface = "wg0";
        bind-interfaces = true;
        cache-size = 5000;
        hostsdir = "/run/chinatsu/hosts";
        host-record = "server.vpn.0upti.me,${ipv4},${ipv6}";
      };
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
      kTLS = true;

      locations."/check" = {
        return = "200";
        extraConfig = "add_header Access-Control-Allow-Origin *;";
      };
    };
  };

  systemd = {
    packages = [ndproxy];
    services.ndproxy.wantedBy = ["multi-user.target"];
  };

  environment = {
    systemPackages = [pkgs.wireguard-tools];
    etc."ndproxy.toml".source = (pkgs.formats.toml {}).generate "ndproxy.toml" {
      ndp."ndp.wireguard" = {
        type = "static";
        proxied_prefix = "2a01:4f9:c010:45c2::/64";
        proxied_ifaces = ["enp1s0"];
      };
    };
  };
}
