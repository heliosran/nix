{pkgs, ...}: {
  services = {
    sickbeard = {
      enable = true;
      package = pkgs.sickgear;
      user = "media";
    };
  };

  services.nginx = {
    upstreams.sickgear = {
      servers."127.0.0.1:8081" = {};
      extraConfig = "keepalive 4;";
    };

    virtualHosts."sickgear.ts.0upti.me".locations."/" = {
      proxyPass = "http://sickgear";
      proxyWebsockets = true;
    };
  };
}
