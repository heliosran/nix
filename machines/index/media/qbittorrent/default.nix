{
  inputs,
  lib,
  pkgs,
  ...
}:
{
  age.secrets."qui/oidc-client-secret" = {
    file = ./secrets/oidc-client-secret.age;
    owner = "media";
  };

  services = {
    qbittorrent = {
      enable = true;
      package = pkgs.qbittorrent-nox.overrideAttrs { separateDebugInfo = true; };
      webuiPort = 8082;
      extraArgs = [ "--confirm-legal-notice" ];
      user = "media";

      serverConfig = {
        Application.FileLogger.Enabled = false;
        BitTorrent = {
          MergeTrackersEnabled = true;
          Session = {
            DefaultSavePath = "/media/Torrents";
            AddTrackersEnabled = true;
            AdditionalTrackers = builtins.readFile "${inputs.trackerlist}/trackers_all.txt";
            AnnounceToAllTrackers = true;
            MaxActiveDownloads = 50;
            MaxActiveUploads = 50;
            MaxActiveCheckingTorrents = 50;
            MaxActiveTorrents = 100;
          };
        };
        Preferences.WebUI.LocalHostAuth = false;
      };
    };

    nginx = {
      upstreams.qui.servers."127.0.0.1:7476" = { };

      virtualHosts."qui.ts.0upti.me".locations."/" = {
        proxyPass = "http://qui";
        proxyWebsockets = true;
      };
    };
  };

  systemd.services.qui = {
    script = "${lib.getExe pkgs.qui} serve";

    wantedBy = [ "multi-user.target" ];
    after = [ "qbittorrent.service" ];

    environment = {
      QUI__HOST = "127.0.0.1";
      QUI__PORT = "7476";
      QUI__METRICS_ENABLED = "true";
      QUI__OIDC_ENABLED = "true";
      QUI__OIDC_ISSUER = "https://auth.0upti.me/oauth2/openid/qui";
      QUI__OIDC_CLIENT_ID = "qui";
      QUI__OIDC_REDIRECT_URL = "https://qui.ts.0upti.me/api/auth/oidc/callback";
      QUI__OIDC_DISABLE_BUILT_IN_LOGIN = "true";
    };

    serviceConfig.EnvironmentFile = "/run/agenix/qui/oidc-client-secret";
  };
}
