{ lib, pkgs, ... }:
{
  imports = [
    ../../shared/platform/netcup.nix
    ../../shared/server.nix

    ../../shared/applications/server/acme
    ../../shared/applications/server/telemt
    ../../shared/applications/server/netbird-relay
    ../../shared/applications/server/nginx.nix
    ../../shared/applications/server/postgres.nix

    ../../shared/applications/monitoring

    ../../shared/applications/netbird-client.nix
    ../../shared/applications/tailscale.nix

    ../../shared/applications/server/wireguard

    ./akkoma

    ./matrix
    ./kanidm.nix
    ./vaultwarden

    ./lemmy.nix

    ./headscale
    ./netbird

    ./miniflux

    ./chinatsu

    ./fileserver.nix

    ./meet

    ./urlwatch/config.nix

    ./0uptime-api
    ./0uptime-ui.nix

    # ../../utils/upgrade-postgres.nix
  ];

  networking.nameservers = [
    "1.1.1.1"
    "1.0.0.1"
    "8.8.8.8"
  ];

  services.networkd-dispatcher = {
    enable = true;
    rules.tailscale-perf = {
      onState = [ "routable" ];
      script = ''
        #!${pkgs.runtimeShell}
        ${lib.getExe pkgs.ethtool} -K ens3 rx-udp-gro-forwarding on rx-gro-list off
      '';
    };
  };

  systemd.network.networks.netcup = {
    address = [ "2a0a:4cc0:c0:a7d3::1/64" ];
    routes = [
      { Gateway = "fe80::1"; }
    ];
  };

  x."0uptime".turn = {
    hostname = "miyuki.r.0upti.me";
    addrs = {
      v4 = "152.53.250.14";
      v6 = "2a0a:4cc0:c0:a7d3::1";
    };
  };
}
