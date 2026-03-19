{ lib, pkgs, ... }:
let
  mkValveJob = name: url: {
    inherit name url;
    filter = [
      { css = "td.link"; }
      "html2text"
      "strip"
    ];
  };

  msiScraper = pkgs.writers.writePython3Bin "msi-scrape" {
    libraries = [ pkgs.python3Packages.httpx ];
  } (builtins.readFile ./msi.py);

  mkMsiJob = name: filters: {
    name = "msi-${name}";
    command = "${lib.getExe msiScraper} '${filters}'";
    filter = [
      {
        jq = "try (.result.downloads | del (.type_title, .os) | flatten | map({ download_title, download_version, download_release })) catch .";
      }
      "format-json"
    ];
    max_tries = 5;
  };

  mkAsusJob = name: url: {
    name = "asus-${name}";
    url = "https://rog.asus.com/support/webapi/ProductV2/${url}";
    filter = [
      { jq = "try ([ .Result.Obj[].Files[] | { Version, Title, Description } ]) catch ."; }
      "format-json"
    ];
  };

  mkAsusFirmwareJob = name: filters: mkAsusJob name "GetPDBIOS?website=global&${filters}";
  mkAsusDriversJob = name: filters: mkAsusJob name "GetPDDrivers?website=global&osid=52&${filters}";

  g14filters = "model=rog-zephyrus-g14-2022&m1id=20279&cpu=GA402RJ";
  z13filters = "model=rog-flow-z13-2025&m1id=30858&cpu=GZ302EA";

  # to figure out IDs:
  # (0..120) | each { curl -X POST -H $'Type: ($in)' -H 'Beta: 1' http://dl.8bitdo.com:8080/firmware/select --silent | jq .list[0].fileName -r } | enumerate | to json
  mk8bitdoJob = name: type: {
    name = "${name}-firmware";
    url = "http://beta.8bitdo.com:8080/firmware/select#${name}";
    method = "POST";
    headers = {
      Beta = "1";
      Type = toString type;
    };
    filter = [
      { jq = "try ([ .list[] | { date, version, readme_en } ]) catch ."; }
      "format-json"
    ];
  };
in
{
  imports = [ ./default.nix ];

  age.secrets."urlwatch/config".file = ./secrets/config.age;

  services.urlwatch = {
    enable = true;
    schedule = "*:0/15";

    settingsFile = "\${CREDENTIALS_DIRECTORY}/config.yaml";

    jobs = [
      {
        name = "kernel.org";
        url = "https://kernel.org/";
        filter = [
          { css = "#releases td:nth-child(2)"; }
          "html2text"
          "strip"
          { grepi = "next"; }
        ];
      }

      (mkValveJob "steamdeck-images" "https://steamdeck-images.steamos.cloud/steamdeck/")
      (mkValveJob "steamdeck-packages" "https://steamdeck-packages.steamos.cloud/archlinux-mirror/sources/jupiter-main/")
      (mkValveJob "steamdeck-packages-holo" "https://steamdeck-packages.steamos.cloud/archlinux-mirror/sources/holo-main/")

      (mkMsiJob "x670-carbon-drivers" "product=MPG-X670E-CARBON-WIFI&type=driver&os=Win11 64")
      (mkMsiJob "x670-carbon-bios" "product=MPG-X670E-CARBON-WIFI&type=bios")

      (mkAsusFirmwareJob "g14-firmware" g14filters)
      (mkAsusDriversJob "g14-drivers" g14filters)
      (mkAsusFirmwareJob "z13-firmware" z13filters)
      (mkAsusDriversJob "z13-drivers" z13filters)
      (mkAsusFirmwareJob "xg32ucwmg-firmware" "model=rog-strix-oled-xg32ucwmg&m1id=32325&cpu=")

      {
        name = "g14-usb4-firmware";
        url = "https://www.asus.com/support/faq/1054277/";
        filter = [
          { css = "div.main-content"; }
          "html2text"
          "strip"
        ];
      }

      (mk8bitdoJob "pro2" 33)
      (mk8bitdoJob "ultimate" 41)
      (mk8bitdoJob "ultimate-receiver" 42)
      (mk8bitdoJob "ultimate-2" 94)
      (mk8bitdoJob "ultimate-2-receiver" 95)
    ];
  };

  systemd.services.urlwatch.serviceConfig.LoadCredential = "config.yaml:/run/agenix/urlwatch/config";
}
