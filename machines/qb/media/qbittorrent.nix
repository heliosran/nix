{pkgs, ...}: {
  users.users.qbittorrent = {
    description = "qBittorrent (headless) Service User";
    isSystemUser = true;
    createHome = true;
    group = "media";
    home = "/var/lib/qbittorrent";
  };

  systemd.services.qbittorrent = {
    description = "qBittorrent (headless)";
    wantedBy = ["multi-user.target"];
    after = ["network.target"];

    serviceConfig = {
      ExecStart = "${pkgs.qbittorrent-nox}/bin/qbittorrent-nox";
      User = "qbittorrent";
      Restart = "on-failure";
    };
  };

  services.nginx = {
    upstreams.qbittorrent = {
      servers."127.0.0.1:8080" = {};
      extraConfig = "keepalive 4;";
    };

    virtualHosts = {
      "qbt.ts.0upti.me" = {
        forceSSL = true;
        useACMEHost = "main";
        kTLS = true;

        locations."/" = {
          proxyPass = "http://qbittorrent";
          proxyWebsockets = true;
        };
      };
    };
  };
}
