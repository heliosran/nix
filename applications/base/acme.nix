{
  # group that will own the certificates
  users.groups.acme = { };

  age.secrets.dns.file = ../../secrets/dns.age;

  security.acme = {
    defaults.email = "me@0upti.me";
    preliminarySelfsigned = false;
    acceptTerms = true;

    certs = {
      main = {
        domain = "0upti.me";
        extraDomainNames = [ "*.0upti.me" "server.vpn.0upti.me" ];
        dnsProvider = "cloudflare";
        credentialsFile = "/run/agenix/dns";
      };
    };
  };
}
