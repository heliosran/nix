{
  imports = [
    ../platform/hetzner.nix
    ../profiles/server.nix

    ../applications/base/acme.nix
    ../applications/base/nginx.nix
    ../applications/base/postgres.nix

    ../applications/fileserver.nix
    ../applications/murmur.nix
    ../applications/netdata.nix
    ../applications/synapse.nix
    ../applications/vaultwarden.nix
    ../applications/wireguard.nix

    ../applications/0uptime-api.nix
    ../applications/0uptime-ui.nix
    ../applications/chinatsu.nix

    ../applications/factorio.nix

    # ../utils/upgrade-postgres.nix
  ];

  networking = {
    hostName = "konata";

    interfaces.enp1s0 = {
      useDHCP = false;

      ipv4.addresses = [{
        address = "95.216.204.176";
        prefixLength = 32;
      }];

      ipv6.addresses = [{
        address = "2a01:4f9:c010:45c2::";
        prefixLength = 64;
      }];
    };
  };
}
