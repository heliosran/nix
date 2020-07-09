{ config, pkgs, ... }:

{
  systemd.services.scw-ipv6 = {
    description = "Scaleway IPv6 configuration loader";
    wantedBy = ["multi-user.target"];
    after = ["network-online.target"];

    script = ''
      #!/${pkgs.bash}/bin/bash
      set -eu

      echo "Downloading metadata..."
      export $(${pkgs.curl}/bin/curl -s http://169.254.42.42/conf | ${pkgs.gnugrep}/bin/grep IPV6_)

      echo "Adding address..."
      ${pkgs.iproute}/bin/ip address add $IPV6_ADDRESS/$IPV6_NETMASK dev ${config.networking.nat.externalInterface} || true

      echo "Adding routes..."
      ${pkgs.iproute}/bin/ip -6 route add default via $IPV6_GATEWAY dev ${config.networking.nat.externalInterface} || true

      echo "Done!"
    '';

    serviceConfig = {
      Type = "oneshot";
    };
  };
}
