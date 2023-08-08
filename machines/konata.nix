{
  imports = [
    ../shared/platform/hetzner.nix
    ../shared/server.nix

    ../shared/applications/server/acme.nix
    ../shared/applications/server/nginx.nix
    ../shared/applications/server/postgres.nix

    ../shared/applications/monitoring
    ../shared/applications/monitoring/nginx_exporter.nix
    ../shared/applications/monitoring/postgres_exporter.nix

    ../shared/applications/tailscale.nix

    ./konata/fileserver.nix
    ./konata/murmur.nix

    ./konata/akkoma.nix
    ./konata/conduit.nix
    ./konata/lemmy.nix
    # ./konata/synapse.nix
    # ./konata/synapse-sliding-sync.nix
    ./konata/vaultwarden.nix

    ./konata/headscale.nix
    ./konata/shadowsocks.nix
    ./konata/wireguard.nix

    ./konata/0uptime-api.nix
    ./konata/0uptime-ui.nix
    ./konata/chinatsu.nix

    ./konata/factorio.nix

    # ../utils/upgrade-postgres.nix
  ];

  networking.nameservers = ["1.1.1.1" "1.0.0.1" "8.8.8.8"];
  systemd.network.networks.hetzner.address = ["95.216.204.176/32" "2a01:4f9:c010:45c2::1/128"];
}
