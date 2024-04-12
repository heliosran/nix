{
  services.prometheus.exporters.node = {
    enable = true;
    enabledCollectors = [
      "processes"
      "systemd"
      "wifi"
    ];
    port = 9002;
  };

  networking.firewall.interfaces.tailscale0.allowedTCPPorts = [ 9002 ];
}
