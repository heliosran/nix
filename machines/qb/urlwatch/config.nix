{
  imports = [./default.nix];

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
          {
            css = "#releases td:nth-child(2)";
          }
          "html2text"
          "strip"
          {
            grepi = "next";
          }
        ];
      }
      {
        name = "linux-firmware";
        url = "https://git.kernel.org/pub/scm/linux/kernel/git/firmware/linux-firmware.git/refs/";
        filter = [
          {
            css = "table.list td:nth-child(1)";
          }
          "html2text"
          "strip"
        ];
      }
      {
        name = "steamdeck";
        url = "https://steamdeck-images.steamos.cloud/steamdeck/";
        filter = [
          {
            css = "td.link";
          }
          "html2text"
          "strip"
        ];
      }
    ];
  };

  systemd.services.urlwatch.serviceConfig.LoadCredential = "urlwatch.yaml:/run/agenix/urlwatch";
}
