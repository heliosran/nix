{
  pkgs,
  modulePath,
  ...
}: {
  imports = [
    ../profiles/platform/oci.nix
    ../profiles/server.nix

    ../applications/base/acme.nix
    ../applications/base/nginx.nix

    ../applications/minecraft.nix

    ../applications/minecraft_exporter.nix
    ../applications/nginx_exporter.nix
    ../applications/node_exporter.nix
  ];

  networking = {
    wireguard.interfaces.wg0 = {
      ips = ["10.10.0.55/16" "fdb0:6e09:474b::37/48"];
      privateKeyFile = "/run/agenix/wireguard-kosmos";

      peers = [
        {
          endpoint = "0upti.me:51820";
          allowedIPs = ["10.10.0.0/16" "fdb0:6e09:474b::/48"];
          publicKey = "4qLu8VJ2Lq/4mTSx9zY8IQwAs02dTvAB0zdySf2mimo=";
          persistentKeepalive = 30;
        }
      ];
    };

    firewall.interfaces.wg0.allowedTCPPorts = [9002 9003 9004];
  };

  age.secrets.wireguard-kosmos.file = ../secrets/wireguard-kosmos.age;
}
