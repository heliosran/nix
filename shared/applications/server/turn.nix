{ lib, config, ... }:
let
  cfg = config.x."0uptime".turn;
  certsDirectory = config.security.acme.certs."${cfg.hostname}".directory;
in
{
  options.x."0uptime".turn = {
    hostname = lib.mkOption {
      type = lib.types.str;
    };
    addrs = {
      v4 = lib.mkOption {
        type = lib.types.str;
      };
      v6 = lib.mkOption {
        type = lib.types.str;
      };
    };
  };

  config = {
    security.acme.certs."${cfg.hostname}" = { };

    services.turn-rs = {
      enable = true;
      settings = {
        server = {
          realm = "0upti.me";
          interfaces = [
            {
              listen = "${cfg.addrs.v4}:3478";
              transport = "tcp";
              external = "${cfg.addrs.v4}:3478";
            }
            {
              listen = "${cfg.addrs.v4}:3478";
              transport = "udp";
              external = "${cfg.addrs.v4}:3478";
            }
            {
              listen = "${cfg.addrs.v4}:5349";
              transport = "tcp";
              ssl = {
                private-key = "${certsDirectory}/key.pem";
                certificate-chain = "${certsDirectory}/fullchain.pem";
              };
              external = "${cfg.addrs.v4}:5349";
            }
            {
              listen = "[${cfg.addrs.v6}]:3478";
              transport = "tcp";
              external = "[${cfg.addrs.v6}]:3478";
            }
            {
              listen = "[${cfg.addrs.v6}]:3478";
              transport = "udp";
              external = "[${cfg.addrs.v6}]:3478";
            }
            {
              listen = "[${cfg.addrs.v6}]:5349";
              transport = "tcp";
              ssl = {
                private-key = "${certsDirectory}/key.pem";
                certificate-chain = "${certsDirectory}/fullchain.pem";
              };
              external = "[${cfg.addrs.v6}]:5349";
            }
          ];
        };
        auth.static-credentials = {
          livekit = "livekit";
          netbird = "netbird";
        };
        prometheus.listen = "127.0.0.1:9090";
      };
    };

    systemd.services.turn-rs = {
      after = [
        "network-online.target"
        "acme-${cfg.hostname}.service"
      ];
      wants = [ "network-online.target" ];
      serviceConfig.SupplementaryGroups = [ "acme" ];
    };

    networking.firewall = {
      allowedTCPPorts = [
        3478
        5349
      ];
      allowedUDPPorts = [ 3478 ];
    };

    environment.etc."alloy/turn-rs.alloy".text = ''
      scrape_local "turn-rs" {
        name = "turn-rs"
        port = 9090
      }
    '';
  };
}
