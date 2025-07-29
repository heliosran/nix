{ pkgs, ... }:
{
  services = {
    resolved.enable = false;

    unbound = {
      enable = true;
      package = pkgs.unbound-full;

      localControlSocketPath = "/run/unbound/control";
      resolveLocalQueries = true;

      settings = {
        server = {
          interface = [
            "lo"
            "br-lan"
          ];
          interface-action = [
            "lo allow"
            "br-lan allow"
          ];

          # private domains, don't DNSSEC
          domain-insecure = [
            "ts.0upti.me."
            "home."
          ];

          # prefetch expiring cache entries
          prefetch = true;

          # allow querying knotd on localhost for .home
          do-not-query-localhost = false;
        };

        remote-control.control-enable = true;

        forward-zone = [
          {
            name = ".";
            forward-addr = [
              "9.9.9.9"
              "149.112.112.112"
              "2620:fe::fe"
              "2620:fe::9"
            ];
          }
        ];

        stub-zone = [
          {
            name = "ts.0upti.me.";
            stub-addr = "100.100.100.100";
            # fall back to global DNS for ts.0upti.me
            stub-first = true;
          }
          {
            name = "home.";
            stub-addr = "127.0.0.1@5353";
          }
        ];

        dnstap = {
          dnstap-enable = true;
          dnstap-socket-path = "/run/splitbrain/dnstap";
          dnstap-log-client-response-messages = true;
        };
      };
    };

    prometheus.exporters.unbound = {
      enable = true;
      group = "unbound";
      unbound.host = "unix:///run/unbound/control";
    };
  };

  environment.etc."alloy/unbound.alloy".text = ''
    scrape_url "unbound" {
      name = "unbound"
      url  = "localhost:9167"
    }
  '';

  networking.firewall.interfaces.br-lan.allowedUDPPorts = [ 53 ];
}
