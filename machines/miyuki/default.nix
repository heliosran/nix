{ lib, pkgs, ... }:
{
  imports = [
    ../../shared/platform/netcup.nix
    ../../shared/server.nix

    ../../shared/applications/server/acme.nix
    ../../shared/applications/server/nginx.nix
    ../../shared/applications/server/postgres.nix

    ../../shared/applications/monitoring

    ../../shared/applications/tailscale.nix

    ../../shared/applications/server/wireguard.nix
    ./chinatsu-enroller.nix

    ./akkoma.nix

    ./grapevine
    ./kanidm.nix
    ./vaultwarden.nix

    ./lemmy.nix

    ./headscale.nix

    ./miniflux.nix

    ./chinatsu.nix

    ./fileserver.nix
    ./murmur.nix

    ../../shared/applications/server/shadowsocks.nix

    ./galene

    ./0uptime-api.nix
    ./0uptime-ui.nix
  ];

  networking = {
    nameservers = [
      "1.1.1.1"
      "1.0.0.1"
      "8.8.8.8"
    ];
    nftables.tables.grchc = {
      family = "inet";
      content = ''
        set GRCHC {
          type ipv4_addr
          elements = {
            185.224.228.0/24,
            185.224.229.0/24,
            185.224.230.0/24,
            185.224.231.0/24,
            195.209.120.0/24,
            195.209.121.0/24,
            195.209.122.0/24,
            195.209.123.0/24,
            212.192.156.0/24,
            212.192.157.0/24,
            212.192.158.0/24
          }
          flags interval
        }

        chain input {
          type filter hook input priority 0
          ip saddr @GRCHC counter drop
        }
      '';
    };
  };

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
}
