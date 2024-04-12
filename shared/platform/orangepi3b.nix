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
      {
        name = "add-uwe5622";
        patch = ../../hacks/orangepi3b/kernel/uwe5622.patch;
        extraStructuredConfig = {
          SPARD_WLAN_SUPPORT = lib.kernel.yes;
          WCN_BSP_DRIVER_BUILDIN = lib.kernel.yes;
          RK_WIFI_DEVICE_UWE5622 = lib.kernel.module;
          WLAN_UWE5622 = lib.kernel.module;
          SPRDWL_NG = lib.kernel.module;
          UNISOC_WIFI_PS = lib.kernel.yes;
          TTY_OVERY_SDIO = lib.kernel.module;
        };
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

  hardware = {
    deviceTree.name = "rockchip/rk3566-orangepi-3b.dtb";
    firmware = [ (pkgs.callPackage ../../hacks/orangepi3b/uwe5622-firmware.nix { }) ];
  };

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
