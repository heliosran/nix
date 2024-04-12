{
  services.prometheus.exporters.nginx = {
    enable = true;
    port = 9004;
    sslVerify = false;
  };

  networking.firewall.interfaces.tailscale0.allowedTCPPorts = [ 9004 ];
}
