{pkgs, ...}: {
  services = {
    klipper = {
      enable = true;
      configFile = ./printer.cfg;

      mutableConfig = true;
      mutableConfigFolder = "/var/lib/moonraker/config";

      user = "moonraker";
      group = "moonraker";
    };

    moonraker = {
      enable = true;
      settings = {
        octoprint_compat = {};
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
      nginx = {
        addSSL = true;
        sslCertificate = "/etc/nginx/ssl.cer";
        sslCertificateKey = "/etc/nginx/ssl.key";
      };
    };

    nginx.clientMaxBodySize = "500M";
  };
}
