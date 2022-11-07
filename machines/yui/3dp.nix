{pkgs, ...}: {
  services = {
    klipper = {
      enable = true;
      configFile = pkgs.fetchurl {
        url = "https://github.com/Klipper3d/klipper/blob/11dd273b34e78b82ec16d22495aa107233ac6779/config/printer-anycubic-vyper-2021.cfg";
        hash = "sha256-6ojHrqZ/jCnaJ6GsYrB3D6dGHuLZAtgBqqHSAyrT53c=";
      };
    };

    moonraker.enable = true;

    fluidd = {
      enable = true;
      hostName = "fluidd.yui.home";
    };
  };
}
