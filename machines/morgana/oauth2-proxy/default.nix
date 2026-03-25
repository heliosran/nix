{
  imports = [ ../../../shared/applications/server/oauth2-proxy-base.nix ];

  age.secrets."oauth2-proxy/secrets" = {
    file = ./secrets/secrets.age;
    owner = "oauth2-proxy";
  };

  services.oauth2-proxy = {
    oidcIssuerUrl = "https://auth.0upti.me/oauth2/openid/morgana";
    clientID = "morgana";

    nginx = {
      domain = "morgana-auth.i.0upti.me";
      virtualHosts."go2rtc.i.0upti.me".allowed_groups = [ "klipper_users@auth.0upti.me" ];
    };
  };
}
