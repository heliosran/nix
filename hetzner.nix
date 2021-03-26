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
    size = 8192;
  }];

  networking = {
    hostName = "konata";

    useDHCP = false;

    defaultGateway = {
      address = "172.31.1.1";
      interface = "enp1s0";
    };

    defaultGateway6 = {
      address = "fe80::1";
      interface = "enp1s0";
    };

    interfaces.enp1s0 = {
      useDHCP = false;

      ipv4.addresses = [{
        address = "95.216.204.176";
        prefixLength = 32;
      }];

      ipv6.addresses = [{
        address = "2a01:4f9:c010:45c2::";
        prefixLength = 64;
      }];
    };
  };

  networking.nat.externalInterface = "enp1s0";
}
