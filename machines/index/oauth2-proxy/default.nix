{
  imports = [ ../../../shared/applications/server/oauth2-proxy-base.nix ];

  age.secrets."oauth2-proxy/secrets" = {
    file = ./secrets/secrets.age;
    owner = "oauth2-proxy";
  };

  services.oauth2-proxy = {
    oidcIssuerUrl = "https://auth.0upti.me/oauth2/openid/index";
    clientID = "index";

    nginx = {
      domain = "index-auth.i.0upti.me";
      virtualHosts = {
        "prowlarr.i.0upti.me".allowed_groups = [ "pirates@auth.0upti.me" ];
        "sonarr.i.0upti.me".allowed_groups = [ "pirates@auth.0upti.me" ];
        "radarr.i.0upti.me".allowed_groups = [ "pirates@auth.0upti.me" ];
        "lidarr.i.0upti.me".allowed_groups = [ "pirates@auth.0upti.me" ];
        "bazarr.i.0upti.me".allowed_groups = [ "pirates@auth.0upti.me" ];
        "bitmagnet.i.0upti.me".allowed_groups = [ "pirates@auth.0upti.me" ];
      };
    };
  };
}
