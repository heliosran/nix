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
      device = "/dev/sda";
    };
  };

  fileSystems."/" = {
    device = "/dev/sda1";
    fsType = "btrfs";
    options = ["compress=zstd"];
  };

  networking = {
    useDHCP = false;
    nat.externalInterface = "enp1s0";
  };

  systemd.network = {
    enable = true;

    networks.hetzner = {
      name = "enp1s0";
      gateway = ["172.31.1.1" "fe80::1"];
      routes = [
        {routeConfig = {Destination = "172.31.1.1";};}
      ];
    };
  };
}
