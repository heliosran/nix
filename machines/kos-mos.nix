{
  pkgs,
  modulePath,
  ...
}: {
  imports = [
    ../shared/platform/oci.nix
    ../shared/server.nix

    ../shared/server/acme.nix
    ../shared/server/nginx.nix

    ../shared/server/node_exporter.nix
    ../shared/server/nginx_exporter.nix
    ../shared/server/cadvisor.nix
    ../shared/server/promtail.nix

    ./kos-mos/minecraft.nix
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
  };

  age.secrets.wireguard-kosmos.file = ../secrets/wireguard-kosmos.age;
}
