{
  imports = [
    ../shared/platform/orangepi3b.nix
    ../shared/server.nix

    ../shared/applications/server/acme.nix
    ../shared/applications/server/nginx.nix

    ../shared/applications/monitoring
    ../shared/applications/monitoring/nginx_exporter.nix

    ../shared/applications/tailscale.nix

    ./morgana/3dp
  ];

  networking = {
    useDHCP = false;
    wireless.iwd = {
      enable = true;
      settings.General = {
        Country = "RU";
        # important! sprdwl_ng does not survive the interface getting removed
        UseDefaultInterface = true;
      };
    };
  };

  systemd.network = {
    enable = true;
    wait-online.anyInterface = true;

    networks = {
      wired = {
        name = "en*";
        DHCP = "yes";
        domains = ["home"];
      };

      wireless = {
        name = "wl*";
        DHCP = "yes";
        domains = ["home"];
      };
    };
  };

  hardware = {
    enableRedistributableFirmware = true;
    opengl.enable = true;
  };

  powerManagement.cpuFreqGovernor = "schedutil";
}
