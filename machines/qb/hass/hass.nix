{ lib, pkgs, ... }:
{
  services = {
    home-assistant = {
      enable = true;

      # FIXME: remove in 2025.4
      package = pkgs.home-assistant.overrideAttrs (old: {
        patches = old.patches or [ ] ++ [
          ../../../hacks/hass-soundbars.patch
        ];

        doInstallCheck = false;
      });

      extraComponents = [
        "androidtv"
        "androidtv_remote"
        "cast" # required by ... something?
        "html5"
        "lg_thinq"
        "met"
        "mobile_app"
        "mqtt"
        "prometheus"
        "smartthings"
        "ssdp" # required by webostv
        "tasmota"
        "webostv"
      ];

      customComponents = with pkgs.home-assistant-custom-components; [
        midea_ac_lan
        moonraker
        tuya_local
        (pkgs.runCommand "ocf-escape-hatch"
          {
            passthru.isHomeAssistantComponent = true;
          }
          ''
            mkdir -p $out/custom_components
            cp -R ${./ocf-escape-hatch} $out/custom_components/smartthings_ocf_escape_hatch
          ''
        )
      ];

      customLovelaceModules = with pkgs.home-assistant-custom-lovelace-modules; [
        decluttering-card
        lg-webos-remote-control
        universal-remote-card
        valetudo-map-card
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
        cloud = { }; # required by smartthings integration for auth
        config = { };
        history = { };
        homeassistant_alerts = { };
        mobile_app = { };
        my = { };
        prometheus = {
          requires_auth = false;
        };
        sun = { };

        mqtt = lib.importJSON ./kettle.json;

        "automation ui" = "!include automations.yaml";
        "script ui" = "!include scripts.yaml";

        shell_command.ding = "${lib.getExe' pkgs.pipewire "pw-play"} ${pkgs.kdePackages.ocean-sound-theme}/share/sounds/ocean/stereo/phone-incoming-call.oga";

        smartthings_ocf_escape_hatch = { };
      };
    };

    nginx = {
      upstreams.hass.servers."127.0.0.1:8123" = { };

      virtualHosts."hass.ts.0upti.me".locations."/" = {
        proxyPass = "http://hass";
        proxyWebsockets = true;
      };
    };

    grafana-agent.settings.metrics.configs = [
      {
        name = "hass";
        scrape_configs = [
          {
            job_name = "hass";
            metrics_path = "/api/prometheus";
            static_configs = [
              {
                targets = [ "localhost:8123" ];
              }
            ];
          }
        ];
      }
    ];
  };

  users.users.hass.extraGroups = [ "pipewire" ];
}
