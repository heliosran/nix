{
  imports = [
    ../profiles/platform/hetzner.nix
    ../profiles/server.nix

    ../applications/base/acme.nix
    ../applications/base/nginx.nix
    ../applications/base/postgres.nix

    ../applications/fileserver.nix
    ../applications/murmur.nix

    ../applications/synapse.nix
    ../applications/vaultwarden.nix
    ../applications/wireguard.nix

    ../applications/0uptime-api.nix
    ../applications/0uptime-ui.nix
    ../applications/chinatsu.nix

    ../applications/factorio.nix

    ../applications/nginx_exporter.nix
    ../applications/postgres_exporter.nix

    ../applications/node_exporter.nix
    ../applications/cadvisor.nix
    ../applications/promtail.nix
    # ../utils/upgrade-postgres.nix
  ];

  boot.kernelPatches = [
    {
      name = "bpf?";
      patch = ../unbpf-all.diff;
    }
  ];

  networking = {
    interfaces.enp1s0 = {
      useDHCP = false;

      ipv4.addresses = [
        {
          address = "95.216.204.176";
          prefixLength = 32;
        }
      ];

      ipv6.addresses = [
        {
          address = "2a01:4f9:c010:45c2::1";
          prefixLength = 64;
        }
      ];
    };
  };
}
