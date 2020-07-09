# things that aren't necessarily hardware specific, 
# but are still to the machine we're running on
{
  boot.loader = {
    systemd-boot.enable = true;
    efi.canTouchEfiVariables = true;
  };

  networking = {
    hostName = "vendetta";
    useDHCP = false;
    interfaces.enp1s0.useDHCP = true;
  };

  networking.nat.externalInterface = "enp1s0";
}
