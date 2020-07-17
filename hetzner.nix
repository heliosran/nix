# things that are specific to the machine we're running on,
# kind of like /etc/nixos/hardware-configuration.conf, but
# with extra steps
{
  imports = [
    <nixpkgs/nixos/modules/profiles/qemu-guest.nix>
    ./common.nix
  ];

  boot = {
    loader = {
      grub = {
        enable = true;
        version = 2;
        device = "/dev/sda";
      };
    };
  };

  fileSystems = {
    "/" = {
      device = "/dev/sda1";
      fsType = "ext4";
    };
  };

  swapDevices = [{
    device = "/swap";
    size = 2048;
  }];

  networking = {
    hostName = "konata";
    useDHCP = false;
    interfaces.enp1s0.useDHCP = true;
  };

  networking.nat.externalInterface = "enp1s0";
}
