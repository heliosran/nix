{
  lib,
  pkgs,
  ...
}:
{
  services = {
    home-assistant = {
      enable = true;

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
            passthru = {
              isHomeAssistantComponent = true;
              domain = "ocf-escape-hatch";
            };
          }
          ''
            mkdir -p $out/custom_components
            cp -R ${./ocf-escape-hatch} $out/custom_components/smartthings_ocf_escape_hatch
          ''
        )
        (
          let
            src = pkgs.fetchFromGitHub {
              owner = "samoswall";
              repo = "polaris-mqtt";
              tag = "v1.0.10";
              hash = "sha256-GxNGZISV/YjMLH2hpoyuyKGvRDiZ3ejI2eJ7o00dqK8=";
            };
          in
          pkgs.runCommand "polaris-mqtt"
            {
              passthru = {
                isHomeAssistantComponent = true;
                domain = "polaris";
              };
            }
            ''
              mkdir -p $out
              cp -R ${src}/custom_components $out/
            ''
        )
      ];

      customLovelaceModules = with pkgs.home-assistant-custom-lovelace-modules; [
        decluttering-card
        lg-webos-remote-control
        universal-remote-card
        valetudo-map-card
      ];

      lovelaceConfigFile = ./lovelace.yaml;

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
  };

  environment.etc."alloy/hass.alloy".text = ''
    scrape_url "hass" {
      name = "hass"
      metrics_path = "/api/prometheus"
      url = "localhost:8123"
    }
  '';

  users.users.hass.extraGroups = [ "pipewire" ];
}
