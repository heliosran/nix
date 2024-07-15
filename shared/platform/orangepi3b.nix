{
  config,
  lib,
  pkgs,
  pkgsHost,
  inputs,
  ...
}:
let
  crossPkgs = pkgsHost.pkgsCross.aarch64-multiplatform;
in
{
  boot = {
    kernelPackages = crossPkgs.linuxPackages_latest;
    kernelPatches = [
      {
        name = "add-orangepi3b-dts";
        patch = ../../hacks/orangepi3b/kernel/board.patch;
      }
    ];
    kernelModules = [
      "sprdbt_tty"
      "sprdwl_ng"
    ];

    loader = {
      grub.enable = false;
      generic-extlinux-compatible.enable = true;
    };

    # initrd.kernelModules = [];
    consoleLogLevel = 7;
  };

  hardware.deviceTree.name = "rockchip/rk3566-orangepi-3b.dtb";

  fileSystems."/" = {
    device = "/dev/disk/by-label/nixos";
    fsType = "ext4";
    options = [ "noatime" ];
  };

  system.build = {
    sdImage = import "${inputs.nixpkgs}/nixos/lib/make-disk-image.nix" {
      name = "orangepi3b-sd-image";
      copyChannel = false;
      inherit config lib pkgs;
    };
    uboot = crossPkgs.callPackage ../../hacks/orangepi3b/uboot { };
  };
}
