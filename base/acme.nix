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
        # TODO: switch back to wildcard cert when available
        # extraDomains = { "*.0upti.me" = null; };
        extraDomains = {
          "api.0upti.me" = null;
          "bw.0upti.me" = null;
          "mail.0upti.me" = null;
          "mumble.0upti.me" = null;
          "netdata.0upti.me" = null;
          "static.0upti.me" = null;
          "www.0upti.me" = null;
        };

        dnsProvider = "cloudflare";
        credentialsFile = "/etc/cloudflare.ini";

        group = "acme";
        allowKeysForGroup = true;
      };
    };
  };
}
