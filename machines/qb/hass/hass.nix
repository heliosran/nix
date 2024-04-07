{
  lib,
  pkgs,
  ...
}: {
  services = {
    home-assistant = {
      enable = true;

      extraComponents = [
        "androidtv"
        "androidtv_remote"
        "cast" # required by ... something?
        "dhcp" # required by esphome
        "esphome"
        "met"
        "mobile_app"
        "mqtt"
        "ssdp" # required by webostv
        "webostv"
      ];

      customComponents = with pkgs.home-assistant-custom-components; [
        midea-air-appliances-lan
        moonraker
        smartthinq-sensors
        yassi
      ];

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

          auth_providers = [
            {
              type = "trusted_networks";
              trusted_networks = [
                "192.168.0.0/16"
                "100.64.0.0/16"
              ];
              allow_bypass_login = true;
            }
            {
              type = "homeassistant";
            }
          ];
        };

        # selected bits of default config
        backup = {};
        config = {};
        history = {};
        homeassistant_alerts = {};
        mobile_app = {};
        my = {};
        sun = {};

        frontend.themes = "!include_dir_merge_named themes";

        mqtt = lib.importJSON ./kettle.json;
      };

      # For HACS
      extraPackages = ps: [ps.aiogithubapi];
    };

    nginx = {
      upstreams.hass = {
        servers."127.0.0.1:8123" = {};
        extraConfig = "keepalive 4;";
      };

      virtualHosts."hass.ts.0upti.me".locations."/" = {
        proxyPass = "http://hass";
        proxyWebsockets = true;
      };
    };
  };
}
