{
  # group that will own the certificates
  users.groups.acme = {};

  security.acme = {
    email = "me@0upti.me";
    preliminarySelfsigned = false;
    acceptTerms = true;

    # TODO remove this when deploying to prod
    server = "https://acme-staging-v02.api.letsencrypt.org/directory";

    certs = {
      main = {
        domain = "0upti.me";
        extraDomains = { "*.0upti.me" = null; };

        dnsProvider = "cloudflare";
        credentialsFile = "/etc/cloudflare.ini";

        group = "acme";
        allowKeysForGroup = true;
      };
    };
  };
}