{ pkgs, modulesPath, ... }:
{
  imports = [
    "${modulesPath}/profiles/qemu-guest.nix"
  ];

  boot = {
    kernelPackages = pkgs.linuxPackages_latest;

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
    useDHCP = false;

    defaultGateway = {
      address = "172.31.1.1";
      interface = "enp1s0";
    };

    defaultGateway6 = {
      address = "fe80::1";
      interface = "enp1s0";
    };
  };

  networking.nat.externalInterface = "enp1s0";
}
