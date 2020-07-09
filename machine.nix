# things that are specific to the machine we're running on,
# kind of like /etc/nixos/hardware-configuration.conf, but
# with extra steps
{
  imports = [
    <nixpkgs/nixos/modules/profiles/qemu-guest.nix>
  ];

  boot = {
    loader = {
      systemd-boot.enable = true;
      efi.canTouchEfiVariables = true;
    };

    kernelParams = ["console=ttyS0" "console=tty1"];
  };

  fileSystems = {
    "/" = {
      device = "/dev/vda1";
      fsType = "ext4";
      options = ["noatime"];
    };
    "/boot" = {
      device = "/dev/vda15";
      fsType = "vfat";
      options = ["noatime"];
    };
  };

  networking = {
    hostName = "vendetta";
    useDHCP = false;
    interfaces.enp2s0.useDHCP = true;
  };

  networking.nat.externalInterface = "enp2s0";
}
