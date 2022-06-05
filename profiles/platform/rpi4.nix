{
  inputs,
  pkgs,
  ...
}: {
  imports = [inputs.nixos-hardware.nixosModules.raspberry-pi-4];

  fileSystems = {
    "/" = {
      device = "/dev/disk/by-label/root";
      fsType = "f2fs";
      options = ["noatime"];
    };

    "/boot" = {
      device = "/dev/disk/by-label/boot";
      fsType = "vfat";
      neededForBoot = true;
    };
  };

  hardware = {
    raspberry-pi."4".dwc2.enable = true;
    wirelessRegulatoryDatabase = true;
  };

  boot = {
    kernelPackages = pkgs.linuxPackages_latest;
    kernelModules = ["g_serial"];
  };

  systemd.services."serial-getty@ttyGS0" = {
    wantedBy = ["getty.target"];
    serviceConfig.Restart = "always";
  };

  powerManagement.cpuFreqGovernor = "ondemand";
}
