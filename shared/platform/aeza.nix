{
  pkgs,
  modulesPath,
  ...
}: {
  imports = ["${modulesPath}/profiles/qemu-guest.nix"];

  boot = {
    kernelPackages = pkgs.linuxPackages_latest;

    loader.grub = {
      enable = true;
      version = 2;
      device = "/dev/vda";
    };
  };

  fileSystems."/" = {
    device = "/dev/vda1";
    fsType = "xfs";
  };

  networking = {
    useDHCP = false;

    defaultGateway = {
      address = "10.0.0.1";
      interface = "ens3";
    };

    # defaultGateway6 = {
    #   address = "2a0e:d602:1:1e2::1";
    #   interface = "ens3";
    # };

    nat.externalInterface = "ens3";
  };

  services.qemuGuest.enable = true;
}
