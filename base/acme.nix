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
        extraDomains = {
          "*.0upti.me" = null;
          "0uptime.club" = null;
          "server.vpn.0upti.me" = null;
        };

        dnsProvider = "cloudflare";
        credentialsFile = "/etc/cloudflare.ini";

        group = "acme";
        allowKeysForGroup = true;
      };
    };
  };
}
