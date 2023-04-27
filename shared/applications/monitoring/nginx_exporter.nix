{
  services.prometheus.exporters.nginx = {
    enable = true;
    port = 9004;
  };

  networking.firewall.interfaces.tailscale0.allowedTCPPorts = [9004];
}
