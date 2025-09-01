{ lib, pkgs, ... }:
let
  msiScraper = pkgs.writers.writePython3Bin "msi-scrape" {
    libraries = [ pkgs.python3Packages.httpx ];
  } (builtins.readFile ./msi.py);

  # to figure out IDs:
  # (0..120) | each { curl -X POST -H $'Type: ($in)' -H 'Beta: 1' http://dl.8bitdo.com:8080/firmware/select --silent | jq .list[0].fileName -r } | enumerate | to json
  mk8bitdoJob = name: type: {
    name = "${name}-firmware";
    url = "http://dl.8bitdo.com:8080/firmware/select#${name}";
    method = "POST";
    headers = {
      Beta = "1";
      Type = toString type;
    };
    filter = [
      { jq = ".list | { date: .date, version: .version, readme: .readme_en }"; }
      "format-json"
    ];
  };
in
{
  imports = [ ./default.nix ];

  age.secrets.urlwatch.file = ../../../secrets/urlwatch.age;

  services.urlwatch = {
    enable = true;
    schedule = "*:0/15";

    settingsFile = "\${CREDENTIALS_DIRECTORY}/urlwatch.yaml";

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
      {
        name = "linux-firmware";
        url = "https://git.kernel.org/pub/scm/linux/kernel/git/firmware/linux-firmware.git/refs/";
        filter = [
          { css = "table.list td:nth-child(1)"; }
          "html2text"
          "strip"
        ];
      }
      {
        name = "steamdeck";
        url = "https://steamdeck-images.steamos.cloud/steamdeck/";
        filter = [
          { css = "td.link"; }
          "html2text"
          "strip"
        ];
      }
      {
        name = "steamdeck-packages";
        url = "https://steamdeck-packages.steamos.cloud/archlinux-mirror/sources/jupiter-main/";
        filter = [
          { css = "td.link"; }
          "html2text"
          "strip"
        ];
      }
      {
        name = "steamdeck-packages-holo";
        url = "https://steamdeck-packages.steamos.cloud/archlinux-mirror/sources/holo-main/";
        filter = [
          { css = "td.link"; }
          "html2text"
          "strip"
        ];
      }
      {
        name = "msi-drivers";
        command = "${lib.getExe msiScraper} 'product=MPG-X670E-CARBON-WIFI&type=driver&os=Win11 64'";
        filter = [ "format-json" ];
        max_tries = 5;
      }
      {
        name = "msi-bios";
        command = "${lib.getExe msiScraper} 'product=MPG-X670E-CARBON-WIFI&type=bios'";
        filter = [ "format-json" ];
        max_tries = 5;
      }
      {
        name = "g14-firmware";
        url = "https://rog.asus.com/support/webapi/ProductV2/GetPDBIOS?website=global&model=rog-zephyrus-g14-2022&pdid=0&m1id=20279&cpu=GA402RJ&LevelTagId=140049&systemCode=rog";
        filter = [ "format-json" ];
      }
      {
        name = "g14-usb4-firmware";
        url = "https://www.asus.com/support/faq/1054277/";
        filter = [
          { css = "div.main-content"; }
          "html2text"
          "strip"
        ];
      }
      {
        name = "g14-drivers";
        url = "https://rog.asus.com/support/webapi/ProductV2/GetPDDrivers?website=global&model=rog-zephyrus-g14-2022&pdid=0&m1id=20279&mode=&cpu=GA402RJ&osid=52&active=&LevelTagId=140049&systemCode=rog";
        filter = [ "format-json" ];
      }
      {
        name = "z13-drivers";
        url = "https://rog.asus.com/support/webapi/ProductV2/GetPDDrivers?website=global&model=rog-flow-z13-2025&pdid=0&m1id=30858&mode=&cpu=&osid=52&active=&LevelTagId=236319&systemCode=rog";
        filter = [ "format-json" ];
      }
      {
        name = "z13-firmware";
        url = "https://rog.asus.com/support/webapi/ProductV2/GetPDBIOS?website=global&model=rog-flow-z13-2025&pdid=0&m1id=30858&cpu=GZ302EA&LevelTagId=236319&systemCode=rog";
        filter = [ "format-json" ];
      }

      (mk8bitdoJob "pro2" 33)
      (mk8bitdoJob "ultimate" 41)
      (mk8bitdoJob "ultimate-receiver" 42)
      (mk8bitdoJob "ultimate-2" 94)
      (mk8bitdoJob "ultimate-2-receiver" 95)
    ];
  };

  systemd.services.urlwatch.serviceConfig.LoadCredential = "urlwatch.yaml:/run/agenix/urlwatch";
}
