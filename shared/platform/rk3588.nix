{ pkgsHost, inputs, ... }:
let
  crossPkgs = pkgsHost.pkgsCross.aarch64-multiplatform;
in
{
  boot = {
    kernelPackages = crossPkgs.linuxPackagesFor (
      crossPkgs.buildLinux {
        version = "6.10.0";
        modDirVersion = "6.10.0";
        src = inputs.linux-rockchip-collabora;
        extraMeta.branch = "6.10";
      }
    );

    # FIXME: upstream?
    kernelPatches = [
      {
        name = "rk3588-build-fix";
        patch = ../../hacks/rk3588-build-fix.patch;
      }
    ];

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
