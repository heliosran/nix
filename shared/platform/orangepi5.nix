{
  config,
  lib,
  pkgs,
  pkgsHost,
  inputs,
  ...
}: let
  crossPkgs = pkgsHost.pkgsCross.aarch64-multiplatform;
in {
  boot = {
    kernelPackages = crossPkgs.linuxPackagesFor (crossPkgs.callPackage ../../hacks/orangepi5/kernel-collabora {
      src = inputs.linux-rockchip-collabora;
    });

    loader = {
      grub.enable = false;
      generic-extlinux-compatible.enable = true;
    };

    initrd.kernelModules = ["ahci_dwc" "phy_rockchip_naneng_combphy" "rockchip_cpufreq"];
    consoleLogLevel = 7;
  };

  hardware.deviceTree.name = "rockchip/rk3588s-orangepi-5.dtb";

  fileSystems = {
    "/" = {
      device = "/dev/disk/by-label/nixos";
      fsType = "ext4";
      options = ["noatime"];
    };
  };

  system.build = {
    sdImage = import "${inputs.nixpkgs}/nixos/lib/make-disk-image.nix" {
      name = "orangepi5-sd-image";
      copyChannel = false;
      inherit config lib pkgs;
    };
    uboot = crossPkgs.callPackage ../../hacks/orangepi5/uboot {};
  };
}
