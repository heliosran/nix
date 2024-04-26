{
  imports = [ ../../shared/applications/server/oauth2-proxy-base.nix ];

  age.secrets.oauth2_proxy_secrets = {
    file = ../../secrets/qb_oauth2_proxy_secrets.age;
    owner = "oauth2_proxy";
  };

  services.oauth2_proxy = {
    oidcIssuerUrl = "https://auth.0upti.me/oauth2/openid/qb";
    clientID = "qb";

    nginx = {
      domain = "qb-auth.ts.0upti.me";
      virtualHosts = {
        "qbt.ts.0upti.me".allowed_groups = [ "pirates@auth.0upti.me" ];
        "prowlarr.ts.0upti.me".allowed_groups = [ "pirates@auth.0upti.me" ];
        "sonarr.ts.0upti.me".allowed_groups = [ "pirates@auth.0upti.me" ];
        "radarr.ts.0upti.me".allowed_groups = [ "pirates@auth.0upti.me" ];
        "lidarr.ts.0upti.me".allowed_groups = [ "pirates@auth.0upti.me" ];
        "bazarr.ts.0upti.me".allowed_groups = [ "pirates@auth.0upti.me" ];

        "hass.ts.0upti.me".allowed_groups = [ "homeowners@auth.0upti.me" ];
        "succ.ts.0upti.me".allowed_groups = [ "homeowners@auth.0upti.me" ];
      };
    };
  };
}
