{
  networking = {
    nat = {
      enable = true;
      enableIPv6 = true;
      internalInterfaces = ["tailscale0"];
    };
  };

  services.tailscale = {
    enable = true;
    useRoutingFeatures = "both";
  };

  systemd.network = {
    enable = true;
    wait-online.ignoredInterfaces = ["tailscale0"];
  };
}
