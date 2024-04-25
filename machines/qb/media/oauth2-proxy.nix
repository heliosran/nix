{
  age.secrets.oauth2_proxy_secrets = {
    file = ../../../secrets/qb_oauth2_proxy_secrets.age;
    owner = "oauth2_proxy";
  };

  services.oauth2_proxy = {
    enable = true;

    provider = "oidc";
    oidcIssuerUrl = "https://auth.0upti.me/oauth2/openid/arrs";
    clientID = "arrs";
    keyFile = "/run/agenix/oauth2_proxy_secrets";

    cookie.domain = ".0upti.me";
    email.domains = [ "*" ];

    extraConfig = {
      code-challenge-method = "S256";
      whitelist-domain = "*.0upti.me";
      reverse-proxy = true;
    };

    nginx = {
      domain = "arr-auth.ts.0upti.me";
      virtualHosts = [
        "qbt.ts.0upti.me"
        "prowlarr.ts.0upti.me"
        "sonarr.ts.0upti.me"
        "radarr.ts.0upti.me"
        "lidarr.ts.0upti.me"
        "bazarr.ts.0upti.me"

        # FIXME: this is disgusting.
        "hass.ts.0upti.me"
        "succ.ts.0upti.me"
      ];
    };
  };
}
