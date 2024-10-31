{
  networking.nat = {
    enable = true;
    internalIPs = [ "10.1.0.0/24" ];
    externalInterface = "wan";
  };
}
