{ config, pkgs, ... }:
{
  age.secrets = {
    meet.file = ../../secrets/meet.age;
    meet-livekit.file = ../../secrets/meet-livekit.age;
    meet-livekit-ingress.file = ../../secrets/meet-livekit-ingress.age;
  };

  services = {
    lasuite-meet = {
      enable = true;
      domain = "meet.0upti.me";

      postgresql.createLocally = true;
      redis.createLocally = true;

      livekit = {
        openFirewall = true;
        keyFile = "/run/agenix/meet-livekit";
        settings = {
          ingress.whip_base_url = "https://meet.0upti.me/whip";
          prometheus_port = 7883;
        };
      };

      settings = {
        OIDC_OP_JWKS_ENDPOINT = "https://auth.0upti.me/oauth2/openid/meet/public_key.jwk";
        OIDC_OP_AUTHORIZATION_ENDPOINT = "https://auth.0upti.me/ui/oauth2";
        OIDC_OP_TOKEN_ENDPOINT = "https://auth.0upti.me/oauth2/token";
        OIDC_OP_USER_ENDPOINT = "https://auth.0upti.me/oauth2/openid/meet/userinfo";
        OIDC_RP_CLIENT_ID = "meet";
        OIDC_RP_SIGN_ALGO = "ES256";
        OIDC_RP_SCOPES = "openid email profile";
        OIDC_USE_PKCE = "true";
        LOGIN_REDIRECT_URL = "https://meet.0upti.me/";
        LOGIN_REDIRECT_URL_FAILURE = "https://meet.0upti.me/";
        LOGOUT_REDIRECT_URL = "https://meet.0upti.me/";
        LIVEKIT_API_URL = "https://meet.0upti.me/livekit";
        LIVEKIT_API_KEY = "meet";
        FRONTEND_IS_SILENT_LOGIN_ENABLED = "0";
        SESSION_COOKIE_AGE = toString (30 * 24 * 60 * 60);
      };

      environmentFile = "/run/agenix/meet";
    };

    livekit = {
      redis.port = 6379;
      ingress = {
        enable = true;
        openFirewall.rtc = true;
        settings = {
          api_key = "ingress";
          ws_url = "ws://localhost:7880/";
          whip_port = 7882;
          prometheus_port = 7884;
        };
        environmentFile = "/run/agenix/meet-livekit-ingress";
      };

      settings.turn =
        let
          certsDirectory = config.security.acme.certs."turn.0upti.me".directory;
        in
        {
          enabled = true;
          domain = "turn.0upti.me";
          tls_port = 5349;
          udp_port = 3479;
          cert_file = "${certsDirectory}/cert.pem";
          key_file = "${certsDirectory}/key.pem";
        };
    };

    nginx.virtualHosts."meet.0upti.me".locations."/whip" = {
      proxyPass = "http://localhost:7882/";
      recommendedProxySettings = true;
      proxyWebsockets = true;
      extraConfig = ''
        rewrite ^/whip/(.*)$ /$1 break;
      '';
    };

    redis.package = pkgs.valkey;
  };

  security.acme.certs."turn.0upti.me".reloadServices = [ "livekit.service" ];

  systemd.services.livekit = {
    after = [ "acme-turn.0upti.me.service" ];
    serviceConfig.SupplementaryGroups = [ "acme" ];
  };

  environment.etc."alloy/livekit.alloy".text = ''
    scrape_url "livekit" {
      name = "livekit"
      url  = "localhost:7883"
    }

    scrape_url "livekit_ingress" {
      name = "livekit_ingress"
      url  = "localhost:7884"
    }
  '';

  networking.firewall = {
    allowedTCPPorts = [ 5349 ];
    allowedUDPPorts = [ 3479 ];
  };
}
