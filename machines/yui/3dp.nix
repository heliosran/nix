{pkgs, ...}: {
  services = {
    klipper = {
      enable = true;
      configFile = pkgs.fetchurl {
        url = "https://raw.githubusercontent.com/Klipper3d/klipper/11dd273b34e78b82ec16d22495aa107233ac6779/config/printer-anycubic-vyper-2021.cfg";
        hash = "sha256-z7nZnQepOvagrNjFYTw+eNvDrdUmFxm94KIiE5X8N7o=";
      };
      user = "moonraker";
      group = "moonraker";
    };

    moonraker = {
      enable = true;
      settings = {
        authorization = {
          force_logins = true;
          cors_domains = [
            "*.home"
          ];
          trusted_clients = [
            "127.0.0.0/8"
            "192.168.1.0/24"
            "::1/128"
            "FE80::/10"
          ];
        };
      };
    };

    fluidd = {
      enable = true;
      hostName = "fluidd.yui.home";
    };
  };
}
