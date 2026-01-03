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

          # log why we SERVFAILed
          log-servfail = true;

          # allow querying knotd on localhost for .home
          do-not-query-localhost = false;

          # don't cache servfail if network is down
          infra-keep-probing = true;

          # give more time for slow queries
          discard-timeout = 5000;

          # more metrics
          extended-statistics = true;
          statistics-cumulative = true;

          # rice
          # https://unbound.docs.nlnetlabs.nl/en/latest/topics/core/performance.html
          num-threads = 4;

          so-reuseport = true;

          msg-cache-slabs = 4;
          rrset-cache-slabs = 4;
          infra-cache-slabs = 4;
          key-cache-slabs = 4;

          rrset-cache-size = "100m";
          msg-cache-size = "50m";

          outgoing-range = 8192;
          num-queries-per-thread = 4096;

          so-rcvbuf = "8m";
          so-sndbuf = "8m";
        };

        remote-control.control-enable = true;

        forward-zone = [
          {
            name = ".";
            forward-addr = [
              "77.88.8.8@853#common.dot.dns.yandex.net"
              "77.88.8.1@853#common.dot.dns.yandex.net"
              "2a02:6b8::feed:0ff@853#common.dot.dns.yandex.net"
              "2a02:6b8:0:1::feed:0ff@853#common.dot.dns.yandex.net"
            ];
            forward-first = true;
            forward-tls-upstream = true;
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
