{ pkgs, nixos-hardware, ... }:
{
  imports = [ nixos-hardware.nixosModules.raspberry-pi-4 ];

  fileSystems = {
    "/" = {
      device = "/dev/disk/by-label/NIXOS_SD";
      fsType = "ext4";
      options = [ "noatime" ];
    };

    "/mnt/firmware" = {
      device = "/dev/disk/by-label/FIRMWARE";
      fsType = "vfat";
    };
  };

  hardware = {
    raspberry-pi."4".dwc2.enable = true;
    wirelessRegulatoryDatabase = true;
  };

  powerManagement.cpuFreqGovernor = "ondemand";

  boot = {
    kernelPackages = pkgs.linuxPackages_latest;
    kernelModules = [ "g_serial" ];
  };

  systemd.services."serial-getty@ttyGS0" = {
    wantedBy = [ "getty.target" ];
    serviceConfig.Restart = "always";
  };

  nixpkgs.localSystem = {
    system = "aarch64-linux";
    config = "aarch64-unknown-linux-gnu";
  };
}
