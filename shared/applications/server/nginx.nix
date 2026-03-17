{ lib, ... }:
{
  options.services.nginx = {
    upstreams = lib.mkOption {
      type = lib.types.attrsOf (
        lib.types.submodule { config.extraConfig = lib.mkOverride 99 "keepalive 8;"; }
      );
    };
    virtualHosts = lib.mkOption {
      type = lib.types.attrsOf (
        lib.types.submodule {
          # Priority slightly above normal explicit values, so it wins against service modules,
          # but still loses to mkForce
          config = lib.mkOverride 99 {
            forceSSL = true;
            enableACME = true;
            acmeRoot = null;
            kTLS = true;
            http3 = true;
            quic = true;
          };

          options.locations = lib.mkOption {
            type = lib.types.attrsOf (
              lib.types.submodule {
                config.extraConfig = ''
                  add_header Alt-Svc 'h3=":$server_port"; ma=86400';
                '';
              }
            );
          };
        }
      );
    };
  };

  config = {
    services = {
      nginx = {
        enable = true;
        enableQuicBPF = true;

        recommendedOptimisation = true;
        recommendedTlsSettings = true;
        recommendedGzipSettings = true;
        recommendedBrotliSettings = true;
        recommendedProxySettings = true;

        resolver.addresses = [ "127.0.0.53" ];

        statusPage = true;

        # Status page doesn't need acme
        virtualHosts.localhost = {
          enableACME = lib.mkForce false;
          forceSSL = lib.mkForce false;
          listen = [
            { addr = "127.0.0.1"; }
            { addr = "[::1]"; }
          ];
        };

        # give Nginx access to our certs
        group = "acme";

        appendHttpConfig = ''
          access_log syslog:server=unix:/dev/log,severity=debug;
        '';

        eventsConfig = ''
          worker_connections 2048;
        '';
      };

      logrotate.enable = false;

      resolved.enable = true;

      prometheus.exporters.nginx = {
        enable = true;
        port = 9004;
        sslVerify = false;
      };
    };

    environment.etc."alloy/nginx.alloy".text = ''
      scrape_local "nginx" {
        name = "nginx"
        port = 9004
      }
    '';

    networking.firewall = {
      allowedTCPPorts = [
        80
        443
      ];
      allowedUDPPorts = [ 443 ];
    };
  };
}
