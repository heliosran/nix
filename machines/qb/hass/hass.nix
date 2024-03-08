{
  services = {
    home-assistant = {
      enable = true;

      extraComponents = [
        "androidtv"
        "androidtv_remote"
        "cast"
        "esphome"
        "met"
        "mobile_app"
        "mqtt"
        "smartthings"
        "webostv"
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

        mqtt.number = [
          {
            unique_id = "kettle_temp";
            name = "Kettle temperature";
            unit_of_measurement = "°C";
            availability = [
              {
                topic = "polaris/86/f1e588819e63a63209881c99892af916/state/error/connection";
                payload_available = "false";
                payload_not_available = "true";
              }
            ];
            state_topic = "polaris/86/f1e588819e63a63209881c99892af916/state/sensor/temperature";
            command_topic = "polaris/86/f1e588819e63a63209881c99892af916/control/temperature";
          }
          {
            unique_id = "kettle_mode";
            name = "Kettle mode";
            availability = [
              {
                topic = "polaris/86/f1e588819e63a63209881c99892af916/state/error/connection";
                payload_available = "false";
                payload_not_available = "true";
              }
            ];
            state_topic = "polaris/86/f1e588819e63a63209881c99892af916/state/mode";
            command_topic = "polaris/86/f1e588819e63a63209881c99892af916/control/mode";
          }
        ];
      };

      extraPackages = ps: [
        # ESPHome integration
        ps.aiodiscover
        ps.scapy
        (ps.buildPythonPackage rec {
          pname = "aiodhcpwatcher";
          version = "0.8.0";
          pyproject = true;

          src = ps.fetchPypi {
            inherit pname version;
            hash = "sha256-PwG2YzQXisy73Y04x0lgf8QMKW62sEN4TZAAXdDggEI=";
          };

          nativeBuildInputs = [ps.poetry-core];
          propagatedBuildInputs = [ps.scapy];
        })

        # LG TV integration
        ps.async-upnp-client
        # HACS
        ps.aiogithubapi
        # moonraker integration
        ps.moonraker-api
        # ThinQ integration
        ps.pycountry
        ps.xmltodict
      ];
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
