{ lib, pkgs, ... }:
{
  imports = [
    ../../shared/platform/netcup.nix
    ../../shared/server.nix

    ../../shared/applications/server/acme.nix
    ../../shared/applications/server/nginx.nix

    ../../shared/applications/monitoring

    ../../shared/applications/tailscale.nix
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

    firewall.allowedUDPPorts = [ 51822 ];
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

  services.nginx.streamConfig = ''
    server {
      listen 51822 udp reuseport;
      proxy_timeout 120s;
      proxy_pass konata.0upti.me:51822;
    }
  '';
}
