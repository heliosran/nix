{ config, ... }:
{
  services.tailscale = {
    enable = true;
    useRoutingFeatures = "both";
  };

  systemd = {
    network.wait-online.ignoredInterfaces = [ "tailscale0" ];
    # FIXME: figure out why autodetect is broken
    services.tailscaled.environment.TS_DEBUG_FIREWALL_MODE = "nftables";
  };

  networking.firewall.allowedUDPPorts = [ config.services.tailscale.port ];

  environment.etc."alloy/tailscale.alloy".text = ''
    scrape "tailscale" {
      name = "tailscale"
      targets = [
        {"__address__" = "100.100.100.100", "instance" = constants.hostname},
      ]
    }
  '';
}
