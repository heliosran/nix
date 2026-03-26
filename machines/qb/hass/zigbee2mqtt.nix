{
  services = {
    zigbee2mqtt = {
      enable = true;
      settings = {
        serial = {
          port = "/dev/serial/by-id/usb-Silicon_Labs_CP2102_USB_to_UART_Bridge_Controller_0001-if00-port0";
          adapter = "zstack";
        };
        availability.enabled = true;
        frontend.enabled = true;
        advanced = {
          channel = 25;
          transmit_power = 20;
        };
      };
    };

    nginx = {
      upstreams.z2m.servers."127.0.0.1:8080" = { };

      virtualHosts."z2m.i.0upti.me".locations."/" = {
        proxyPass = "http://z2m";
        proxyWebsockets = true;
      };
    };
  };
}
