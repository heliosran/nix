let
  secrets = import (../secrets.nix);
in
{
  networking = {
    nat = {
      enable = true;
      internalInterfaces = ["wg0"];
    };

    firewall = {
      allowedUDPPorts = [51820];
      trustedInterfaces = ["wg0"];
    };
    
    wireguard.interfaces.wg0 = {
      ips = ["10.10.0.1/16" "fdb0:6e09:474b::1/48"];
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
    '';
  };
}