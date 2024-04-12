{ pkgs, ... }:
{
  systemd = {
    packages = [ pkgs.qbittorrent-nox ];
    services."qbittorrent-nox@media" = {
      wantedBy = [ "multi-user.target" ];
      overrideStrategy = "asDropin";
    };
  };

  services.nginx = {
    upstreams.qbittorrent = {
      servers."127.0.0.1:8082" = { };
      extraConfig = "keepalive 4;";
    };

    virtualHosts."qbt.ts.0upti.me".locations."/" = {
      proxyPass = "http://qbittorrent";
      proxyWebsockets = true;
    };
  };

  networking.firewall = {
    allowedTCPPorts = [ 50873 ];
    allowedUDPPorts = [ 50873 ];
  };
}
