{
  # group that will own the certificates
  users.groups.acme = {};

  security.acme = {
    email = "me@0upti.me";
    preliminarySelfsigned = false;
    acceptTerms = true;

    certs = {
      main = {
        domain = "0upti.me";
        extraDomainNames = ["*.0upti.me" "0uptime.club" "server.vpn.0upti.me"];
        dnsProvider = "cloudflare";
        credentialsFile = "/etc/cloudflare.ini";
      };
    };
  };
}
