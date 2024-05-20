{ lib, ... }:
{
  options.security.acme.certs = lib.mkOption {
    type = lib.types.attrsOf (
      lib.types.submodule {
        config = {
          dnsProvider = "cloudflare";
          dnsResolver = "1.1.1.1:53";
          environmentFile = "/run/agenix/dns";
        };
      }
    );
  };

  config = {
    # group that will own the certificates
    users.groups.acme = { };

    age.secrets.dns.file = ../../../secrets/dns.age;

    security.acme = {
      defaults.email = "me@0upti.me";
      acceptTerms = true;
    };

    services.nginx.virtualHosts.localhost.enableACME = lib.mkForce false;
  };
}
