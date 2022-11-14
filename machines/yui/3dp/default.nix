{pkgs, ...}: {
  imports = [./vyper.nix];

  services = {
    klipper = {
      enable = true;

      user = "moonraker";
      group = "moonraker";

      settings = {
        # these need to be calibrated per-printer
        extruder = {
          control = "pid";
          pid_kp = 28.798;
          pid_ki = 1.362;
          pid_kd = 152.269;
        };

        heater_bed = {
          control = "pid";
          pid_kp = 57.411;
          pid_ki = 0.667;
          pid_kd = 1235.764;
        };

        probe.z_offset = -0.225;

        "bed_mesh default" = {
          version = 1;
          points = [
            "-3.195000, -3.070000, -2.920000, -2.810000, -2.700000, -2.597500"
            "-3.272500, -3.122500, -3.000000, -2.897500, -2.705000, -2.640000"
            "-3.330000, -3.240000, -3.120000, -2.985000, -2.747500, -2.617500"
            "-3.340000, -3.215000, -3.122500, -3.025000, -2.762500, -2.635000"
            "-3.385000, -3.270000, -3.092500, -2.992500, -2.797500, -2.647500"
            "-3.497500, -3.280000, -3.100000, -3.012500, -2.835000, -2.732500"
          ];
          x_count = 6;
          y_count = 6;
          mesh_x_pps = 2;
          mesh_y_pps = 2;
          algo = "bicubic";
          tension = 0.2;
          min_x = 15.0;
          max_x = 230.0;
          min_y = 15.0;
          max_y = 230.0;
        };

        virtual_sdcard.path = "/var/lib/moonraker/gcode";
      };
    };

    moonraker = {
      enable = true;
      allowSystemControl = true;
      settings = {
        octoprint_compat = {};
        history = {};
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

  # mostly unnecessary but sure
  security.polkit.enable = true;
}
