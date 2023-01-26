{lib, ...}: {
  boot.kernel.sysctl = {
    "net.ipv4.conf.all.forwarding" = true;
    "net.ipv6.conf.all.forwarding" = true;
  };

  services.tailscale = {
    enable = true;
    useRoutingFeatures = "both";
  };

  systemd.network.wait-online.ignoredInterfaces = ["tailscale0"];
}
