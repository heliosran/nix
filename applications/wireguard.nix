let
  secrets = import (../secrets.nix);
  ipv4 = "10.10.0.1";
  ipv6 = "fdb0:6e09:474b::1";
in
{
  networking = {
    nat = {
      enable = true;
      internalInterfaces = ["wg0"];
    };

    firewall = {
      allowedUDPPorts = [51820];

      # FIXME: this is somehow necessary, when it really shouldn't be
      trustedInterfaces = ["wg0"];
    };

    wireguard.interfaces.wg0 = {
      ips = ["${ipv4}/16" "${ipv6}/48"];
      listenPort = 51820;
      privateKey = secrets.wireguard.privateKey;
    };
  };

  services.dnsmasq = {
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

  networking.firewall.interfaces.wg0 = {
    allowedTCPPorts = [53];
    allowedUDPPorts = [53];
  };

  services.nginx.virtualHosts."server.vpn.0upti.me" = {
    listen = [
      { addr = "${ipv4}"; port = 80; }
      { addr = "[${ipv6}]"; port = 80; }
      { addr = "${ipv4}"; port = 443; ssl = true; }
      { addr = "[${ipv6}]"; port = 443; ssl = true; }
    ];

    forceSSL = true;
    useACMEHost = "main";

    locations = {
      "/check" = {
        return = "200";
        extraConfig = "add_header Access-Control-Allow-Origin *;";
      };
    };
  };
}
