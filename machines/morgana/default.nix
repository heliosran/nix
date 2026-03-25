{
  imports = [
    ../../shared/platform/orangepi3b.nix
    ../../shared/server.nix

    ../../shared/applications/server/acme
    ../../shared/applications/server/nginx.nix

    ../../shared/applications/monitoring

    ../../shared/applications/netbird-client.nix
    ../../shared/applications/tailscale.nix

    ./3dp
    ./oauth2-proxy
  ];

  networking = {
    useDHCP = false;
    firewall.allowedUDPPorts = [ 5353 ]; # mDNS
  };

  systemd.network = {
    enable = true;
    wait-online.anyInterface = true;

    networks.wired = {
      name = "en*";
      DHCP = "yes";
      domains = [ "home" ];
      networkConfig.MulticastDNS = true;
    };
  };

  hardware.enableRedistributableFirmware = true;

  powerManagement.cpuFreqGovernor = "schedutil";
}
