{
  config,
  lib,
  pkgs,
  inputs,
  ...
}:
{
  boot = {
    kernelPackages = pkgs.linuxPackages_latest;

    # Needed to fit NVMe buffers
    kernelParams = [ "cma=128M" ];

    loader = {
      grub.enable = false;
      generic-extlinux-compatible.enable = true;
    };

    initrd.kernelModules = [
      "phy_rockchip_naneng_combphy"
    ];

    consoleLogLevel = 7;
  };

  hardware.deviceTree.name = "rockchip/rk3566-orangepi-3b-v1.1.dtb";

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
  };
}
