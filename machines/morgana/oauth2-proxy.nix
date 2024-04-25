{
  age.secrets.oauth2_proxy_secrets = {
    file = ../../secrets/morgana_oauth2_proxy_secrets.age;
    owner = "oauth2_proxy";
  };

  services.oauth2_proxy = {
    enable = true;

    provider = "oidc";
    oidcIssuerUrl = "https://auth.0upti.me/oauth2/openid/klipper";
    clientID = "klipper";
    keyFile = "/run/agenix/oauth2_proxy_secrets";

    cookie.domain = ".0upti.me";
    email.domains = [ "*" ];

    extraConfig = {
      code-challenge-method = "S256";
      whitelist-domain = "*.0upti.me";
      reverse-proxy = true;
    };

    nginx = {
      domain = "klipper-auth.ts.0upti.me";
      virtualHosts = [
        "fluidd.ts.0upti.me"
        "go2rtc.ts.0upti.me"
      ];
    };
  };
}
