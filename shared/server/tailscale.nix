{
  services.tailscale = {
    enable = true;
    useRoutingFeatures = "both";
  };

  systemd.network = {
    enable = true;
    wait-online.ignoredInterfaces = ["tailscale0"];
  };
}
