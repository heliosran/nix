{
  services.prometheus.exporters.nginx = {
    enable = true;
    port = 9004;
  };

  networking.firewall.interfaces.wg0.allowedTCPPorts = [9004];
}
