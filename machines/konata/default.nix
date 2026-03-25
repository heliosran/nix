{ lib, pkgs, ... }:
{
  imports = [
    ../../shared/platform/hetzner.nix
    ../../shared/server.nix

    ../../shared/applications/server/acme
    ../../shared/applications/server/telemt
    ../../shared/applications/server/netbird-relay
    ../../shared/applications/server/nginx.nix

    ../../shared/applications/monitoring

    ../../shared/applications/netbird-client.nix
    ../../shared/applications/tailscale.nix

    ../../shared/applications/server/wireguard

    ./chinatsu-enroller

    ./factorio.nix

    ./telemt-proxy.nix

    # ../../utils/upgrade-postgres.nix
  ];

  networking.nameservers = [
    "1.1.1.1"
    "1.0.0.1"
    "8.8.8.8"
  ];

  systemd.network.networks.hetzner.address = [
    "95.216.204.176/32"
    "2a01:4f9:c010:45c2::1/128"
  ];

  services.networkd-dispatcher = {
    enable = true;
    rules.tailscale-perf = {
      onState = [ "routable" ];
      script = ''
        #!${pkgs.runtimeShell}
        ${lib.getExe pkgs.ethtool} -K enp1s0 rx-udp-gro-forwarding on rx-gro-list off
      '';
    };
  };

  x."0uptime".turn = {
    hostname = "konata.r.0upti.me";
    addrs = {
      v4 = "95.216.204.176";
      v6 = "2a01:4f9:c010:45c2::1";
    };
  };
}
