{ pkgs, ... }:
{
  systemd = {
    packages = [ pkgs.qbittorrent-nox ];
    services."qbittorrent-nox@media" = {
      wantedBy = [ "multi-user.target" ];
      overrideStrategy = "asDropin";
    };

    services.flood = {
      wantedBy = [ "multi-user.target" ];
      wants = [ "qbittorrent-nox@media.service" ];
      after = [ "qbittorrent-nox@media.service" ];
      serviceConfig = {
        DynamicUser = true;
        StateDirectory = "flood";
        ExecStart = "${pkgs.flood}/bin/flood --port=8081 --rundir=%S/flood --auth=none --qburl=http://localhost:8082 --qbuser= --qbpass=";
      };
    };
  };

  services.nginx = {
    upstreams = {
      flood = {
        servers."127.0.0.1:8081" = { };
        extraConfig = "keepalive 4;";
      };
      qbittorrent = {
        servers."127.0.0.1:8082" = { };
        extraConfig = "keepalive 4;";
      };
    };

    virtualHosts = {
      "flood.ts.0upti.me".locations."/" = {
        proxyPass = "http://flood";
        proxyWebsockets = true;
      };

      "qbt.ts.0upti.me".locations."/" = {
        proxyPass = "http://qbittorrent";
        proxyWebsockets = true;
      };
    };
  };

  networking.firewall = {
    allowedTCPPorts = [ 50873 ];
    allowedUDPPorts = [ 50873 ];
  };
}
