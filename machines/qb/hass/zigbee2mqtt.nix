{ pkgs, ... }:
{
  services = {
    zigbee2mqtt = {
      enable = true;
      package = pkgs.zigbee2mqtt_2;
      settings = {
        serial = {
          port = "/dev/ttyUSB0";
          adapter = "ember";
          rtscts = false;
        };
        availability.enabled = true;
        frontend.enabled = true;
      };
    };

    nginx = {
      upstreams.z2m.servers."127.0.0.1:8080" = { };

      virtualHosts."z2m.ts.0upti.me".locations."/" = {
        proxyPass = "http://z2m";
        proxyWebsockets = true;
      };
    };
  };
}
