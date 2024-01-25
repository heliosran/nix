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
    kernelPackages = crossPkgs.linuxPackagesFor (crossPkgs.buildLinux {
      version = "6.8.0-rc1";
      modDirVersion = "6.8.0-rc1";

      src = inputs.linux-rockchip-collabora;
      kernelPatches = [];

      extraMeta.branch = "6.8";
    });

    loader = {
      grub.enable = false;
      generic-extlinux-compatible.enable = true;
    };

    initrd.kernelModules = ["ahci_dwc" "phy_rockchip_naneng_combphy" "rockchip_cpufreq"];
    consoleLogLevel = 7;
  };

  hardware = {
    deviceTree.name = "rockchip/rk3588s-orangepi-5.dtb";
    firmware = [
      (
        let
          firmwareFile = pkgs.fetchurl {
            url = "https://gitlab.com/rk3588_linux/linux/libmali/-/raw/linux-5.10/firmware/g610/mali_csffw.bin";
            hash = "sha256-Jn+Vj35jBluM22whGVJvkvCGCyN2rUsAvMEhcn1sTtU=";
          };
        in
          pkgs.runCommand "g610-firmware" {} ''
            install -Dm444 ${firmwareFile} $out/lib/firmware/arm/mali/arch10.8/mali_csffw.bin
          ''
      )
    ];
    opengl.package =
      (pkgs.mesa.overrideAttrs (old: {
        version = "24.0.0";
        src = inputs.mesa-panthor;
        patches = builtins.filter (p: !(lib.strings.hasInfix "000" p)) old.patches;

        # Mesa checks libgbm version to match the driver. So, lie.
        postPatch =
          old.postPatch
          + ''
            echo "${pkgs.mesa.version}" > VERSION
          '';
      }))
      .drivers;
  };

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
