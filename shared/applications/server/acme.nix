{
  # group that will own the certificates
  users.groups.acme = {};

  age.secrets.dns.file = ../../../secrets/dns.age;

  security.acme = {
    defaults.email = "me@0upti.me";
    acceptTerms = true;

    certs = {
      main = {
        domain = "0upti.me";
        extraDomainNames = ["*.0upti.me" "*.ts.0upti.me" "*.vpn.0upti.me" "syncv3.matrix.0upti.me"];
        dnsProvider = "cloudflare";
        credentialsFile = "/run/agenix/dns";
      };
    };
  };
}
