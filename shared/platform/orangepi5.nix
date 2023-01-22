{
  config,
  lib,
  pkgs,
  pkgsHost,
  inputs,
  ...
}: {
  boot = {
    kernelPackages = pkgs.linuxPackagesFor (pkgsHost.pkgsCross.aarch64-multiplatform.callPackage ../../hacks/orangepi5-kernel {});
    loader = {
      grub.enable = false;
      generic-extlinux-compatible.enable = true;
    };
    growPartition = true;
  };

  hardware.deviceTree.name = "rockchip/rk3588s-orangepi-5.dtb";

  fileSystems = {
    "/" = {
      device = "/dev/mmcblk0p1";
      fsType = "ext4";
      options = ["noatime"];
    };
  };

  nixpkgs.overlays = [
    (final: super: {makeModulesClosure = x: super.makeModulesClosure (x // {allowMissing = true;});})
  ];

  # powerManagement.cpuFreqGovernor = "ondemand";

  system.build.sdImage = import "${inputs.nixpkgs}/nixos/lib/make-disk-image.nix" {
    name = "orangepi5-sd-image";
    copyChannel = false;
    inherit config lib pkgs;
  };
}
