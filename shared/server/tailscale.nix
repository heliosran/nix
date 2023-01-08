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

    # FIXME: tailscale should set it by itself but it doesn't set the DNS for some reason?
    networks = {
      tailscale = {
        name = "tailscale0";
        dns = ["100.100.100.100"];
        domains = ["0uptime.ts.0upti.me"];
      };
    };
  };
}
