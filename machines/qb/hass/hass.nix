{
  services = {
    home-assistant = {
      enable = true;
      config = {
        http = {
          use_x_forwarded_for = true;
          server_host = "127.0.0.1";
          trusted_proxies = "127.0.0.1";
        };

        homeassistant = {
          unit_system = "metric";
          time_zone = "Europe/Moscow";
          temperature_unit = "C";
          longitude = "37.6173";
          latitude = "55.7558";
        };

        default_config = {};
      };

      extraPackages = ps: [
        # ???
        ps.radios

        # TV
        ps.aiowebostv

        # Google Cast
        ps.pychromecast

        # Printer
        ps.moonraker-api

        # MQTT
        ps.paho-mqtt
      ];
    };

    nginx = {
      upstreams.hass = {
        servers."127.0.0.1:8123" = {};
        extraConfig = "keepalive 4;";
      };

      virtualHosts."hass.ts.0upti.me" = {
        forceSSL = true;
        useACMEHost = "main";
        kTLS = true;

        locations."/" = {
          proxyPass = "http://hass";
          proxyWebsockets = true;
        };
      };
    };
  };
}
