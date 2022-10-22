{
  networking = {
    nat = {
      enable = true;
      enableIPv6 = true;
      internalInterfaces = ["tailscale0"];
    };

    firewall.checkReversePath = "loose";
  };

  services.tailscale.enable = true;

  systemd.network = {
    networks.tailscale = {
      name = "tailscale0";
      linkConfig.Unmanaged = true;
    };
    wait-online.anyInterface = true;
  };
}
