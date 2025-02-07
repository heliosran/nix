{ lib, pkgs, ... }:
{
  services = {
    home-assistant = {
      enable = true;

      extraComponents = [
        "androidtv"
        "androidtv_remote"
        "cast" # required by ... something?
        "matter"
        "met"
        "mobile_app"
        "mqtt"
        "ssdp" # required by webostv
        "tasmota"
        "thread"
        "usb" # required by matter
        "webostv"
      ];

      customComponents = with pkgs.home-assistant-custom-components; [
        midea_ac_lan
        moonraker
        smartthinq-sensors
        (tuya_local.overrideAttrs {
          version = "2025.1.2-unstable-2025-02-07";

          src = pkgs.fetchFromGitHub {
            owner = "K900";
            repo = "tuya-local";
            rev = "7737826f1e171fcb9a80b06776b79007f94ad903";
            hash = "sha256-GrfZ3g9aIh7ok+wTla5snK3ej0E2a+ApD4dpxgrgszw=";
          };
        })
        yassi
      ];

      customLovelaceModules = with pkgs.home-assistant-custom-lovelace-modules; [
        button-card
        decluttering-card
        lg-webos-remote-control
        universal-remote-card
        valetudo-map-card
        (pkgs.callPackage ./cards { })
      ];

      lovelaceConfig = lib.importJSON (
        pkgs.runCommand "lovelace.json" { nativeBuildInputs = [ pkgs.yq ]; } ''
          yq . < ${./lovelace.yaml} > $out
        ''
      );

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
              type = "command_line";
              command = lib.getExe (
                pkgs.writers.writePython3Bin "hass-auth" { libraries = [ pkgs.python3Packages.ldap3 ]; } (
                  builtins.readFile ./ldap_auth.py
                )
              );
              meta = true;
            }
          ];
        };

        # selected bits of default config
        backup = { };
        config = { };
        history = { };
        homeassistant_alerts = { };
        mobile_app = { };
        my = { };
        sun = { };

        mqtt = lib.importJSON ./kettle.json;

        "automation ui" = "!include automations.yaml";
      };
    };

    matter-server.enable = true;

    nginx = {
      upstreams.hass.servers."127.0.0.1:8123" = { };

      virtualHosts."hass.ts.0upti.me".locations."/" = {
        proxyPass = "http://hass";
        proxyWebsockets = true;
      };
    };
  };
}
