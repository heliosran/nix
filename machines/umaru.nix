{
  imports = [
    ../shared/platform/aeza.nix
    ../shared/server.nix

    ../shared/server/acme.nix
    ../shared/server/nginx.nix
    ../shared/server/postgres.nix

    ../shared/server/node_exporter.nix
    ../shared/server/nginx_exporter.nix
    ../shared/server/postgres_exporter.nix
    ../shared/server/cadvisor.nix
    ../shared/server/promtail.nix

    ./umaru/fileserver.nix
    ./umaru/murmur.nix

    ./umaru/synapse.nix
    ./umaru/vaultwarden.nix
    ./umaru/wireguard.nix

    ./umaru/0uptime-api.nix
    ./umaru/0uptime-ui.nix
    ./umaru/chinatsu.nix

    # ./umaru/factorio.nix

    # ../utils/upgrade-postgres.nix
  ];

  networking = {
    interfaces.ens3 = {
      useDHCP = false;

      ipv4.addresses = [
        {
          address = "79.137.196.137";
          prefixLength = 32;
        }
      ];
      # FIXME: borked
      # ipv6.addresses = [
      #   {
      #     address = "2a0e:d602:1:1e2::2";
      #     prefixLength = 64;
      #   }
      #   {
      #     address = "fe80::5054:ff:fe17:3712";
      #     prefixLength = 64;
      #   }
      # ];
    };
  };
}
