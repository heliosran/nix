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
}
