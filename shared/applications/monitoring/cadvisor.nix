{
  services.cadvisor = {
    enable = true;
    port = 9010;
    listenAddress = "0.0.0.0";
  };

  networking.firewall.interfaces.tailscale0.allowedTCPPorts = [ 9010 ];
}
