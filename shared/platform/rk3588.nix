{ pkgsHost, inputs, ... }:
let
  crossPkgs = pkgsHost.pkgsCross.aarch64-multiplatform;
in
{
  boot = {
    kernelPackages = crossPkgs.linuxPackagesFor (
      crossPkgs.buildLinux {
        version = "6.10.0-rc3";
        modDirVersion = "6.10.0-rc3";
        src = inputs.linux-rockchip-collabora;
        extraMeta.branch = "6.10";
      }
    );

    loader = {
      grub.enable = false;
      generic-extlinux-compatible.enable = true;
    };

    growPartition = true;

    initrd.kernelModules = [
      "ahci_dwc"
      "phy_rockchip_naneng_combphy"
    ];
    consoleLogLevel = 7;
  };

  hardware.graphics.enable = true;

  fileSystems = {
    "/" = {
      device = "/dev/disk/by-label/nixos";
      fsType = "ext4";
      options = [ "noatime" ];
    };
  };
}
