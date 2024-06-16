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
    ./morgana/oauth2-proxy.nix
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
    firewall.allowedUDPPorts = [ 5353 ]; # mDNS
  };

  systemd.network = {
    enable = true;
    wait-online.anyInterface = true;

    networks = {
      wired = {
        name = "en*";
        DHCP = "yes";
        domains = [ "home" ];
        networkConfig.MulticastDNS = true;
      };

      wireless = {
        name = "wl*";
        DHCP = "yes";
        domains = [ "home" ];
        networkConfig.MulticastDNS = true;
      };
    };
  };

  hardware = {
    enableRedistributableFirmware = true;
    graphics.enable = true;
  };

  powerManagement.cpuFreqGovernor = "schedutil";
}
