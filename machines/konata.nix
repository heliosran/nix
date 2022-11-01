{
  imports = [
    ../shared/platform/hetzner.nix
    ../shared/server.nix

    ../shared/server/acme.nix
    ../shared/server/nginx.nix
    ../shared/server/postgres.nix

    ../shared/server/node_exporter.nix
    ../shared/server/nginx_exporter.nix
    ../shared/server/postgres_exporter.nix
    ../shared/server/cadvisor.nix
    ../shared/server/promtail.nix

    ../shared/server/tailscale-exit-node.nix

    ./konata/fileserver.nix
    ./konata/murmur.nix

    ./konata/synapse.nix
    ./konata/pleroma.nix
    ./konata/vaultwarden.nix

    ./konata/headscale.nix
    ./konata/wireguard.nix

    ./konata/0uptime-api.nix
    ./konata/0uptime-ui.nix
    ./konata/chinatsu.nix

    ./konata/factorio.nix

    # ../utils/upgrade-postgres.nix
  ];

  networking.nameservers = ["1.1.1.1" "1.0.0.1" "8.8.8.8"];
  systemd.network.networks.hetzner.address = ["95.216.204.176/32" "2a01:4f9:c010:45c2::1/64"];
}
