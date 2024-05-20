{ lib, ... }:
{
  options.security.acme.certs = lib.mkOption {
    type = lib.types.attrsOf (
      lib.types.submodule {
        # Nginx stop touching these PLEASE.
        config = lib.mkForce {
          dnsProvider = "cloudflare";
          dnsResolver = "1.1.1.1:53";
          environmentFile = "/run/agenix/dns";
          webroot = null;
        };
      }
    );
  };
  config = {
    users.groups.acme = { };

    age.secrets.dns.file = ../../../secrets/dns.age;

    security.acme = {
      defaults.email = "me@0upti.me";
      acceptTerms = true;
    };
  };
}
